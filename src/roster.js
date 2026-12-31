import { language } from './i18n.js'

// Each fighter keeps the same combat identity when the interface language changes.
function fighter(id, name, short, color, style, code, speed, power, life, bio) {
  return {
    id,
    name,
    short,
    color,
    style,
    code,
    speed,
    power,
    life,
    get title() {
      return bio[language].title
    },
    get move() {
      return bio[language].move
    },
    get superName() {
      return bio[language].superName
    },
    get tip() {
      return bio[language].tip
    },
  }
}
export const roster = [
  fighter('rust', 'Rust', 'RUST', '#ff8325', 'wheel', 'panic!()', 0.95, 1.05, 1.03, {
    zh: {
      title: '铁钳先锋',
      move: '所有权飞轮',
      superName: '借用终结',
      tip: '投出会折返的齿轮，回程也能命中。',
    },
    en: {
      title: 'Ironclaw',
      move: 'Ownership Wheel',
      superName: 'Borrow Breaker',
      tip: 'Throw a gear that can hit again on its way back.',
    },
  }),
  fighter('python', 'Python', 'PYTHON', '#53aaff', 'fangs', 'while True', 1.02, 0.98, 1, {
    zh: { title: '缠斗术士', move: '切片双牙', superName: '无限循环', tip: '连续吐出两颗快慢不同的毒牙。' },
    en: {
      title: 'Coil Mage',
      move: 'Slice Fangs',
      superName: 'Infinite Loop',
      tip: 'Fire two venomous fangs at different speeds.',
    },
  }),
  fighter('js', 'JavaScript', 'JS', '#ffdb27', 'delay', 'await x', 1.1, 1, 0.96, {
    zh: { title: '闪电猫', move: '异步闪电', superName: '事件风暴', tip: '在对手脚下留下标记，延迟落雷。' },
    en: {
      title: 'Volt Cat',
      move: 'Async Bolt',
      superName: 'Event Storm',
      tip: 'Mark the ground under your rival for a delayed strike.',
    },
  }),
  fighter('go', 'Go', 'GO', '#33f2fb', 'clone', 'go f()', 1.15, 0.95, 0.96, {
    zh: { title: '疾速地鼠', move: '协程分身', superName: '并发暴走', tip: '放出两个向前奔袭的协程分身。' },
    en: {
      title: 'Speedy Gopher',
      move: 'Goroutine Rush',
      superName: 'Parallel Frenzy',
      tip: 'Send two goroutine doubles charging forward.',
    },
  }),
  fighter('cpp', 'C++', 'C++', '#b781ff', 'slash', '++power', 0.88, 1.13, 1.08, {
    zh: { title: '重装骑士', move: '模板重斩', superName: '超频巨剑', tip: '横斩近处对手，把目标挑飞。' },
    en: {
      title: 'Armored Knight',
      move: 'Template Slash',
      superName: 'Overclock Blade',
      tip: 'Launch a nearby rival with a sweeping slash.',
    },
  }),
  fighter('java', 'Java', 'JAVA', '#ff6841', 'steam', 'throw e', 0.96, 1.04, 1.03, {
    zh: {
      title: '热浪拳手',
      move: '蒸汽喷射',
      superName: '虚拟机过载',
      tip: '喷出连击蒸汽，克制空中突进。',
    },
    en: {
      title: 'Heatwave Boxer',
      move: 'Steam Burst',
      superName: 'JVM Overload',
      tip: 'Catch airborne rivals in a multi-hit jet of steam.',
    },
  }),
  fighter('ts', 'TypeScript', 'TS', '#52a0ff', 'homing', 'never', 1.01, 0.97, 1, {
    zh: { title: '深蓝夜枭', move: '类型追踪', superName: '类型封印', tip: '追踪箭会向对手的高度弯折。' },
    en: {
      title: 'Dusk Owl',
      move: 'Type Tracker',
      superName: 'Type Lock',
      tip: 'Fire an arrow that curves to follow your rival’s height.',
    },
  }),
  fighter('moonbit', 'MoonBit', 'MOONBIT', '#ff388c', 'dash', 'moon run', 1.17, 0.97, 0.93, {
    zh: { title: '月影飞兔', move: '月弧飞踢', superName: '新月连闪', tip: '高速突进飞踢，命中可接重击。' },
    en: {
      title: 'Moonshadow Hare',
      move: 'Lunar Kick',
      superName: 'Crescent Blitz',
      tip: 'Dash in with a flying kick. Chain into Heavy on hit.',
    },
  }),
  fighter('c', 'C', 'C', '#a7d1e9', 'ram', '*ptr', 0.87, 1.07, 1.085, {
    zh: {
      title: '钢角犀牛',
      move: '指针冲撞',
      superName: '内存爆破',
      tip: '蓄力后带着霸体冲锋，抵御一次攻击。',
    },
    en: {
      title: 'Ironhorn Rhino',
      move: 'Pointer Rush',
      superName: 'Memory Blast',
      tip: 'Wind up, then charge through one incoming hit.',
    },
  }),
  fighter('cs', 'C#', 'C#', '#6cf893', 'bounce', 'yield!', 1.04, 0.99, 0.98, {
    zh: { title: '翡翠小龙', move: '委托飞刃', superName: '龙焰领域', tip: '斜向掷刃，落地后会弹起。' },
    en: {
      title: 'Jade Drake',
      move: 'Delegate Blade',
      superName: 'Dragonfire Zone',
      tip: 'Throw a blade that bounces off the ground.',
    },
  }),
  fighter('swift', 'Swift', 'SWIFT', '#ff7950', 'upper', 'try!', 1.14, 1, 0.95, {
    zh: {
      title: '赤羽猎手',
      move: '雨燕升空',
      superName: '极速掠影',
      tip: '升空上挑，适合拦截跳跃或追击。',
    },
    en: {
      title: 'Scarlet Hunter',
      move: 'Swift Ascent',
      superName: 'Sonic Streak',
      tip: 'Rise into an uppercut to intercept jumps or juggle.',
    },
  }),
  fighter('kotlin', 'Kotlin', 'KOTLIN', '#fd66e6', 'blink', '!!', 1.09, 0.96, 0.95, {
    zh: { title: '幻彩狐', move: '空值穿梭', superName: '协程幻境', tip: '闪到目标身边，从侧后方出击。' },
    en: {
      title: 'Prism Fox',
      move: 'Null Shift',
      superName: 'Coroutine Mirage',
      tip: 'Blink past your rival and strike from behind.',
    },
  }),
  fighter('php', 'PHP', 'PHP', '#abaaff', 'quake', 'echo 1', 0.83, 1.02, 1.1, {
    zh: { title: '巨力象', move: '数组震荡', superName: '全栈地震', tip: '跺脚放出沿地面推进的震波。' },
    en: {
      title: 'Mighty Elephant',
      move: 'Array Quake',
      superName: 'Full Stack Fault',
      tip: 'Stomp to send a shock wave along the ground.',
    },
  }),
  fighter('ruby', 'Ruby', 'RUBY', '#ff385c', 'drain', 'gem push', 1.09, 0.96, 0.95, {
    zh: { title: '红晶翼蝠', move: '宝石汲取', superName: '血色宝石', tip: '红晶命中后回复少量生命。' },
    en: {
      title: 'Crystal Bat',
      move: 'Gem Drain',
      superName: 'Crimson Gem',
      tip: 'Recover a little health when the red crystal hits.',
    },
  }),
  fighter('lua', 'Lua', 'LUA', '#898cff', 'meteor', 'end', 0.99, 1, 1.02, {
    zh: { title: '星夜巫猫', move: '残月坠击', superName: '满月降临', tip: '召来一颗斜向坠落的月石。' },
    en: {
      title: 'Starlit Familiar',
      move: 'Moonfall',
      superName: 'Full Moon',
      tip: 'Call down a moonstone at a steep angle.',
    },
  }),
  fighter('zig', 'Zig', 'ZIG', '#ffb738', 'zig', 'comptime', 1.16, 0.99, 0.94, {
    zh: { title: '电光蜂', move: '折线突刺', superName: '零耗爆闪', tip: '先上升再斜刺，越过低空飞弹。' },
    en: {
      title: 'Spark Bee',
      move: 'Zigzag Sting',
      superName: 'Zero-Cost Flash',
      tip: 'Rise over low shots, then dive in with a sting.',
    },
  }),
  fighter('dart', 'Dart', 'DART', '#42e3d1', 'tri', 'dart run', 1.07, 0.98, 0.96, {
    zh: {
      title: '飞镖忍蛙',
      move: '三向飞镖',
      superName: '飞镖暴雨',
      tip: '三枚飞镖呈扇形散开，近身可多次命中。',
    },
    en: {
      title: 'Ninja Frog',
      move: 'Triple Dart',
      superName: 'Dart Storm',
      tip: 'Fan out three darts. Land multiple hits up close.',
    },
  }),
  fighter('scala', 'Scala', 'SCALA', '#ff454e', 'steps', 'match!', 0.96, 1.03, 1.04, {
    zh: { title: '赤鳞龙', move: '阶梯烈焰', superName: '熔岩回旋', tip: '三道火柱依次从地面升起。' },
    en: {
      title: 'Scarlet Drake',
      move: 'Flame Steps',
      superName: 'Lava Spiral',
      tip: 'Raise three pillars of fire in quick succession.',
    },
  }),
  fighter('elixir', 'Elixir', 'ELIXIR', '#d696ff', 'portal', '|> burst', 1, 0.99, 0.99, {
    zh: {
      title: '紫焰精灵',
      move: '管道传送',
      superName: '不灭凤凰',
      tip: '在对手身后开门，反向射出火球。',
    },
    en: {
      title: 'Violet Wisp',
      move: 'Pipe Portal',
      superName: 'Eternal Phoenix',
      tip: 'Open a portal behind your rival to fire at their back.',
    },
  }),
  fighter('haskell', 'Haskell', 'HASKELL', '#be9cff', 'lazy', 'lambda', 0.92, 1.08, 1.04, {
    zh: {
      title: '函数山羊',
      move: '惰性光球',
      superName: '无限递归',
      tip: '光球先悬停，随后加速扑向目标。',
    },
    en: {
      title: 'Lambda Ram',
      move: 'Lazy Orb',
      superName: 'Recursion Loop',
      tip: 'Launch a hovering orb that speeds toward its target.',
    },
  }),
  fighter('r', 'R', 'R', '#89baff', 'arc', 'sum()', 1.02, 0.98, 1, {
    zh: { title: '统计浣熊', move: '正态抛射', superName: '概率极限', tip: '沿抛物线丢出两枚弹球。' },
    en: {
      title: 'Stats Raccoon',
      move: 'Bell Curve',
      superName: 'Limit Theorem',
      tip: 'Lob two bouncing balls in an arc.',
    },
  }),
  fighter('julia', 'Julia', 'JULIA', '#88f879', 'spread', 'mul!', 1.03, 1, 0.99, {
    zh: { title: '三色花灵', move: '多重派发', superName: '奇点绽放', tip: '三色种子以不同速度接连飞出。' },
    en: {
      title: 'Tri-Bloom',
      move: 'Multi Dispatch',
      superName: 'Singular Bloom',
      tip: 'Launch three colored seeds at different speeds.',
    },
  }),
  fighter('ocaml', 'OCaml', 'OCAML', '#ffc14f', 'sand', 'match', 0.94, 1.02, 1.04, {
    zh: { title: '沙丘驼客', move: '模式沙暴', superName: '沙海奔流', tip: '放出一阵缓慢推进的旋风。' },
    en: {
      title: 'Dune Wanderer',
      move: 'Pattern Storm',
      superName: 'Desert Surge',
      tip: 'Release a slow-moving whirlwind.',
    },
  }),
  fighter('bash', 'Bash', 'BASH', '#66ff96', 'beam', 'sudo', 0.96, 1.03, 1.04, {
    zh: {
      title: '终端机兵',
      move: '命令射线',
      superName: '超级用户',
      tip: '瞄准后发射贯穿屏幕的水平光束。',
    },
    en: {
      title: 'Terminal Bot',
      move: 'Command Beam',
      superName: 'Superuser',
      tip: 'Aim, then fire a beam across the entire stage.',
    },
  }),
]
export const byId = Object.fromEntries(roster.map((a) => [a.id, a]))
export const modes = ['cpu', 'versus', 'arcade', 'training']
export const levels = ['easy', 'normal', 'hard']
export const players = ['1P', '2P']
export const playerColors = ['#caff39', '#ff508e']
