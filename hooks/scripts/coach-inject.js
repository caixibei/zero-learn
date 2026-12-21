#!/usr/bin/env node
/**
 * zero-learn 的 PostToolUse 钩子。
 *
 * 职责只有一件事：学习者（或代理代他）跑完一条**课堂范围内**的命令后，
 * 把「命令 + 输出末尾」送进当前回合，让主代理据实判断下一步该问什么。
 *
 * 设计约束：
 * 1. 任何异常都必须静默退出 0，钩子不允许把会话搞崩。
 * 2. coach 为 off、无当前课程、命令不命中练习正则时，一律什么都不做。
 * 3. 输出进上下文前先脱敏，密码与连接串不得进入。
 * 4. 同一会话 2 秒内只注入一次，避免命令连发时刷屏。
 */
'use strict';

const fs = require('fs');
const path = require('path');
const os = require('os');

const { decideIntervention } = require('./coach-policy');

// 注入的输出上限。够看清报错与结果，又不至于把整份日志塞进上下文
const MAX_OUTPUT_CHARS = 1200;
const THROTTLE_MS = 2000;
const TERMINAL_TOOL_PATTERN = /terminal/i;
const ERROR_PATTERN = /(^|\n)\s*(ERROR|FATAL|PANIC|syntax error|could not|does not exist|permission denied|connection refused|失败|错误)/i;

function readStdin() {
  return new Promise((resolve) => {
    let raw = '';
    process.stdin.setEncoding('utf8');
    process.stdin.on('data', (chunk) => { raw += chunk; });
    process.stdin.on('end', () => resolve(raw));
    process.stdin.on('error', () => resolve(''));
  });
}

function stateRoot() {
  return process.env.ZERO_LEARN_HOME || path.join(os.homedir(), 'thinker', 'vault', 'learning');
}

function readActive() {
  try {
    const raw = fs.readFileSync(path.join(stateRoot(), 'active.json'), 'utf8');
    const parsed = JSON.parse(raw);
    return parsed && typeof parsed === 'object' ? parsed : null;
  } catch {
    // 没有 active.json 说明当前没在上课，属于正常情况
    return null;
  }
}

function pickCommand(toolInput) {
  if (!toolInput || typeof toolInput !== 'object') return '';
  return String(toolInput.command || toolInput.cmd || toolInput.script || toolInput.text || '');
}

function flatten(value) {
  if (value == null) return '';
  if (typeof value === 'string') return value;
  if (Array.isArray(value)) return value.map(flatten).filter(Boolean).join('\n');
  if (typeof value === 'object') {
    const keys = ['stdout', 'stderr', 'output', 'content', 'text', 'result', 'error', 'body'];
    const parts = [];
    for (const key of keys) {
      if (value[key] != null) parts.push(flatten(value[key]));
    }
    if (parts.length) return parts.join('\n');
    try {
      return JSON.stringify(value);
    } catch {
      return '';
    }
  }
  return String(value);
}

function pickOutput(payload) {
  return flatten(payload.tool_result || payload.tool_response || payload.toolResult || '');
}

function pickExitCode(payload) {
  const result = payload.tool_result || payload.tool_response || payload.toolResult;
  if (result && typeof result === 'object' && typeof result.exitCode === 'number') return result.exitCode;
  return null;
}

/** 密码、连接串、令牌不进入上下文 */
function redact(text) {
  return String(text)
    .replace(/(password\s*[=:]\s*)("[^"]*"|'[^']*'|\S+)/gi, '$1[已脱敏]')
    .replace(/(pgpassword\s*[=:]\s*)\S+/gi, '$1[已脱敏]')
    .replace(/postgres(?:ql)?:\/\/[^@\s/]+@/gi, 'postgres://[已脱敏]@')
    .replace(/(Bearer\s+)[A-Za-z0-9._~+/-]{12,}/g, '$1[已脱敏]');
}

function tail(text, limit) {
  const value = String(text || '');
  return value.length <= limit ? value : `…（前略）\n${value.slice(-limit)}`;
}

function isThrottled(sessionId) {
  const safeId = String(sessionId || 'anon').replace(/[^\w-]/g, '');
  const stamp = path.join(os.tmpdir(), `zero-learn-${safeId}.stamp`);
  try {
    const stat = fs.statSync(stamp);
    if (Date.now() - stat.mtimeMs < THROTTLE_MS) return true;
  } catch {
    // 首次运行没有戳记，继续走
  }
  try {
    fs.writeFileSync(stamp, String(Date.now()));
  } catch {
    // 临时目录不可写时放弃限流，宁可不限也不能中断教学
  }
  return false;
}

function buildBrief(ctx, decision) {
  const lines = [
    `[zero-learn] 课程 ${ctx.course} 处于陪练模式（步骤 ${ctx.step || '未标注'}）。`,
    `学习者刚执行：${ctx.command.split('\n')[0].slice(0, 200)}`,
    ctx.isError ? '输出出现错误特征。' : '命令执行完毕。',
    '输出末尾：',
    '```',
    ctx.output || '（没有拿到输出文本，按「看不见」处理：先让学习者贴一行结果）',
    '```',
    `按 references/02-observation.md 先判断这一步对/错，再按 references/03-coaching.md 的干预阶梯回应。`,
    `本次策略：kind=${decision.kind}；${decision.brief || '无额外指示'}`,
    `硬约束：最多一句判断 + 一个问题；不要整段讲解；不要替学习者敲下一条命令。`
  ];
  return lines.join('\n');
}

async function main() {
  const payload = JSON.parse(await readStdin() || '{}');
  const toolName = String(payload.tool_name || '');

  // 只关心命令行类工具；其他工具即使是课堂操作也与陪练无关
  if (!(toolName === 'Bash' || TERMINAL_TOOL_PATTERN.test(toolName))) return;

  const active = readActive();
  if (!active || active.coach === 'off') return;

  const command = pickCommand(payload.tool_input);
  const practice = String(active.practice || '');

  // 没配置课堂命令特征时保持静默：宁可漏，也不要对无关命令插话
  if (!practice) return;

  // 取不到命令文本时不注入。read_terminal 这类纯取证工具没有 command 字段，
  // 放行会把刚读到的终端内容再送一遍，同一份证据进两次上下文。
  if (!command || !new RegExp(practice, 'i').test(command)) return;

  if (isThrottled(payload.session_id)) return;

  const rawOutput = pickOutput(payload);
  const ctx = {
    course: String(active.slug || ''),
    step: String(active.last_step || ''),
    command: redact(command),
    output: redact(tail(rawOutput, MAX_OUTPUT_CHARS)),
    isError: ERROR_PATTERN.test(rawOutput),
    exitCode: pickExitCode(payload)
  };

  const decision = decideIntervention(ctx) || {};
  if (!decision.speak) return;

  const brief = buildBrief(ctx, decision);
  process.stdout.write(JSON.stringify({
    hookSpecificOutput: {
      hookEventName: 'PostToolUse',
      additionalContext: brief
    },
    systemMessage: brief
  }));
}

main().catch(() => {
  // 钩子永不阻塞主流程
  process.exit(0);
});