'use strict';

/**
 * 课堂节奏策略：学习者每次跑完一条课堂命令，这里决定老师要不要开口。
 *
 * 钩子已经替你做完了取证（命令、输出末尾、是否报错、退出码），
 * 这里只回答一个问题：**此刻说话，是帮他，还是打断他？**
 *
 * <p>四个档位的意思：</p>
 * <ul>
 *   <li>{@code silent} — 完全不注入。他正在连续推进，或这次执行没有新增信息。</li>
 *   <li>{@code probe} — 注入，让学习者先自己说：「你觉得报错第一行在说什么？」</li>
 *   <li>{@code correct} — 注入，指位置或给方向：问题在哪一层，不给完整命令。</li>
 *   <li>{@code record-gap} — 注入，要求主代理把这次现象登记进缺口台账。</li>
 * </ul>
 *
 * <p>三条约束，决定了这个函数应该长什么样：</p>
 * <ul>
 *   <li>纯函数：只读 {@code ctx}，不发请求、不写文件、不抛异常。</li>
 *   <li>默认闭嘴：拿不准就返回 silent，判断错一次比不判断更伤信任。</li>
 *   <li>不能只按 {@code isError} 二分：报错也要区分第一次错与同类第二次错，
 *       否则要么每次都抢答，要么每次都沉默；退出码 0 也不等于通过。</li>
 * </ul>
 *
 * <p>学习者贴代码走的是 D 审阅通道，不经过这里——本函数只管控制台。</p>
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
  // TODO(human): 在这里写你的课堂节奏策略（约 10-20 行）。
  // 提示：先用 ctx.isError / ctx.exitCode / ctx.output 把现场分成几类，
  //       再决定每一类是沉默、追问还是指位置；别写成一长串 if 套 if。
  return { speak: false, kind: 'silent', brief: '' };
}

module.exports = { decideIntervention };