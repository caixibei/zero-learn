'use strict';

/**
 * 课堂节奏策略：学习者每次跑完一条课堂命令，这里决定老师要不要开口。
 *
 * 钩子已经替你做完了取证（命令、输出末尾、是否报错、退出码），
 * 这里只回答一个问题：**此刻说话，是帮他，还是打断他？**
 *
 * @param {Object} ctx 本次执行的现场信息
 * @param {string}  ctx.course    课程 slug
 * @param {string}  ctx.step      当前步骤，例如 "u2/l3"；可能为空
 * @param {string}  ctx.command   刚执行的命令（已脱敏，单行可能很长）
 * @param {string}  ctx.output    输出末尾，最多 1200 字符（已脱敏）
 * @param {boolean} ctx.isError   输出里是否出现错误特征
 * @param {number|null} ctx.exitCode 退出码；拿不到时为 null
 * @returns {{speak: boolean, kind: 'silent'|'probe'|'correct'|'record-gap', brief: string}}
 *   speak=false 表示这次完全不注入；kind 是给主代理的语气提示；
 *   brief 是注入给主代理的一行指令（不是给学习者看的原话），可为空。
 */
function decideIntervention(ctx) {
  // TODO(human): 在这里写你的课堂节奏策略。
  return { speak: false, kind: 'silent', brief: '' };
}

module.exports = { decideIntervention };