///|
pub(all) struct Bio {
  title : String
  special : String
  super_name : String
  tip : String
}

///|
let profiles : Map[String, (Bio, Bio)] = {
  "rust": (
    {
      title: "铁钳先锋",
      special: "所有权飞轮",
      super_name: "借用终结",
      tip: "投出会折返的齿轮，回程也能命中。",
    },
    {
      title: "Ironclaw",
      special: "Ownership Wheel",
      super_name: "Borrow Breaker",
      tip: "Throw a gear that can hit again on its way back.",
    },
  ),
  "python": (
    {
      title: "缠斗术士",
      special: "切片双牙",
      super_name: "无限循环",
      tip: "连续吐出两颗快慢不同的毒牙。",
    },
    {
      title: "Coil Mage",
      special: "Slice Fangs",
      super_name: "Infinite Loop",
      tip: "Fire two venomous fangs at different speeds.",
    },
  ),
  "js": (
    {
      title: "闪电猫",
      special: "异步闪电",
      super_name: "事件风暴",
      tip: "在对手脚下留下标记，延迟落雷。",
    },
    {
      title: "Volt Cat",
      special: "Async Bolt",
      super_name: "Event Storm",
      tip: "Mark the ground under your rival for a delayed strike.",
    },
  ),
  "go": (
    {
      title: "疾速地鼠",
      special: "协程分身",
      super_name: "并发暴走",
      tip: "放出两个向前奔袭的协程分身。",
    },
    {
      title: "Speedy Gopher",
      special: "Goroutine Rush",
      super_name: "Parallel Frenzy",
      tip: "Send two goroutine doubles charging forward.",
    },
  ),
  "cpp": (
    {
      title: "重装骑士",
      special: "模板重斩",
      super_name: "超频巨剑",
      tip: "横斩近处对手，把目标挑飞。",
    },
    {
      title: "Armored Knight",
      special: "Template Slash",
      super_name: "Overclock Blade",
      tip: "Launch a nearby rival with a sweeping slash.",
    },
  ),
  "java": (
    {
      title: "热浪拳手",
      special: "蒸汽喷射",
      super_name: "虚拟机过载",
      tip: "喷出连击蒸汽，克制空中突进。",
    },
    {
      title: "Heatwave Boxer",
      special: "Steam Burst",
      super_name: "JVM Overload",
      tip: "Catch airborne rivals in a multi-hit jet of steam.",
    },
  ),
  "ts": (
    {
      title: "深蓝夜枭",
      special: "类型追踪",
      super_name: "类型封印",
      tip: "追踪箭会向对手的高度弯折。",
    },
    {
      title: "Dusk Owl",
      special: "Type Tracker",
      super_name: "Type Lock",
      tip: "Fire an arrow that curves to follow your rival’s height.",
    },
  ),
  "moonbit": (
    {
      title: "月影飞兔",
      special: "月弧飞踢",
      super_name: "新月连闪",
      tip: "高速突进飞踢，命中可接重击。",
    },
    {
      title: "Moonshadow Hare",
      special: "Lunar Kick",
      super_name: "Crescent Blitz",
      tip: "Dash in with a flying kick. Chain into Heavy on hit.",
    },
  ),
  "c": (
    {
      title: "钢角犀牛",
      special: "指针冲撞",
      super_name: "内存爆破",
      tip: "蓄力后带着霸体冲锋，抵御一次攻击。",
    },
    {
      title: "Ironhorn Rhino",
      special: "Pointer Rush",
      super_name: "Memory Blast",
      tip: "Wind up, then charge through one incoming hit.",
    },
  ),
  "cs": (
    {
      title: "翡翠小龙",
      special: "委托飞刃",
      super_name: "龙焰领域",
      tip: "斜向掷刃，落地后会弹起。",
    },
    {
      title: "Jade Drake",
      special: "Delegate Blade",
      super_name: "Dragonfire Zone",
      tip: "Throw a blade that bounces off the ground.",
    },
  ),
  "swift": (
    {
      title: "赤羽猎手",
      special: "雨燕升空",
      super_name: "极速掠影",
      tip: "升空上挑，适合拦截跳跃或追击。",
    },
    {
      title: "Scarlet Hunter",
      special: "Swift Ascent",
      super_name: "Sonic Streak",
      tip: "Rise into an uppercut to intercept jumps or juggle.",
    },
  ),
  "kotlin": (
    {
      title: "幻彩狐",
      special: "空值穿梭",
      super_name: "协程幻境",
      tip: "闪到目标身边，从侧后方出击。",
    },
    {
      title: "Prism Fox",
      special: "Null Shift",
      super_name: "Coroutine Mirage",
      tip: "Blink past your rival and strike from behind.",
    },
  ),
  "php": (
    {
      title: "巨力象",
      special: "数组震荡",
      super_name: "全栈地震",
      tip: "跺脚放出沿地面推进的震波。",
    },
    {
      title: "Mighty Elephant",
      special: "Array Quake",
      super_name: "Full Stack Fault",
      tip: "Stomp to send a shock wave along the ground.",
    },
  ),
  "ruby": (
    {
      title: "红晶翼蝠",
      special: "宝石汲取",
      super_name: "血色宝石",
      tip: "红晶命中后回复少量生命。",
    },
    {
      title: "Crystal Bat",
      special: "Gem Drain",
      super_name: "Crimson Gem",
      tip: "Recover a little health when the red crystal hits.",
    },
  ),
  "lua": (
    {
      title: "星夜巫猫",
      special: "残月坠击",
      super_name: "满月降临",
      tip: "召来一颗斜向坠落的月石。",
    },
    {
      title: "Starlit Familiar",
      special: "Moonfall",
      super_name: "Full Moon",
      tip: "Call down a moonstone at a steep angle.",
    },
  ),
  "zig": (
    {
      title: "电光蜂",
      special: "折线突刺",
      super_name: "零耗爆闪",
      tip: "先上升再斜刺，越过低空飞弹。",
    },
    {
      title: "Spark Bee",
      special: "Zigzag Sting",
      super_name: "Zero-Cost Flash",
      tip: "Rise over low shots, then dive in with a sting.",
    },
  ),
  "dart": (
    {
      title: "飞镖忍蛙",
      special: "三向飞镖",
      super_name: "飞镖暴雨",
      tip: "三枚飞镖呈扇形散开，近身可多次命中。",
    },
    {
      title: "Ninja Frog",
      special: "Triple Dart",
      super_name: "Dart Storm",
      tip: "Fan out three darts. Land multiple hits up close.",
    },
  ),
  "scala": (
    {
      title: "赤鳞龙",
      special: "阶梯烈焰",
      super_name: "熔岩回旋",
      tip: "三道火柱依次从地面升起。",
    },
    {
      title: "Scarlet Drake",
      special: "Flame Steps",
      super_name: "Lava Spiral",
      tip: "Raise three pillars of fire in quick succession.",
    },
  ),
  "elixir": (
    {
      title: "紫焰精灵",
      special: "管道传送",
      super_name: "不灭凤凰",
      tip: "在对手身后开门，反向射出火球。",
    },
    {
      title: "Violet Wisp",
      special: "Pipe Portal",
      super_name: "Eternal Phoenix",
      tip: "Open a portal behind your rival to fire at their back.",
    },
  ),
  "haskell": (
    {
      title: "函数山羊",
      special: "惰性光球",
      super_name: "无限递归",
      tip: "光球先悬停，随后加速扑向目标。",
    },
    {
      title: "Lambda Ram",
      special: "Lazy Orb",
      super_name: "Recursion Loop",
      tip: "Launch a hovering orb that speeds toward its target.",
    },
  ),
  "r": (
    {
      title: "统计浣熊",
      special: "正态抛射",
      super_name: "概率极限",
      tip: "沿抛物线丢出两枚弹球。",
    },
    {
      title: "Stats Raccoon",
      special: "Bell Curve",
      super_name: "Limit Theorem",
      tip: "Lob two bouncing balls in an arc.",
    },
  ),
  "julia": (
    {
      title: "三色花灵",
      special: "多重派发",
      super_name: "奇点绽放",
      tip: "三色种子以不同速度接连飞出。",
    },
    {
      title: "Tri-Bloom",
      special: "Multi Dispatch",
      super_name: "Singular Bloom",
      tip: "Launch three colored seeds at different speeds.",
    },
  ),
  "ocaml": (
    {
      title: "沙丘驼客",
      special: "模式沙暴",
      super_name: "沙海奔流",
      tip: "放出一阵缓慢推进的旋风。",
    },
    {
      title: "Dune Wanderer",
      special: "Pattern Storm",
      super_name: "Desert Surge",
      tip: "Release a slow-moving whirlwind.",
    },
  ),
  "bash": (
    {
      title: "终端机兵",
      special: "命令射线",
      super_name: "超级用户",
      tip: "瞄准后发射贯穿屏幕的水平光束。",
    },
    {
      title: "Terminal Bot",
      special: "Command Beam",
      super_name: "Superuser",
      tip: "Aim, then fire a beam across the entire stage.",
    },
  ),
}
