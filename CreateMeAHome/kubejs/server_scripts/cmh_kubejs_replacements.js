// priority: 80

// Cache des mods chargés pour éviter les appels répétés à Platform.isLoaded
const CMH_LOADED_MODS = {
  chalk: Platform.isLoaded('chalk'),
  farmersdelight: Platform.isLoaded('farmersdelight'),
  sereneseasons: Platform.isLoaded('sereneseasons'),
  create: Platform.isLoaded('create')
}

var CMH_STARTER_TAG = 'cmh_received_starter_kit'
var CMH_CAMPFIRE_RADIUS = 8
var CMH_CAMPFIRE_RADIUS_SQ = CMH_CAMPFIRE_RADIUS * CMH_CAMPFIRE_RADIUS
var CMH_CAMPFIRE_CHECK_INTERVAL = 40

var CMH_SLEEPING_BAG_COLORS = [
  'white',
  'orange',
  'magenta',
  'light_blue',
  'yellow',
  'lime',
  'pink',
  'gray',
  'light_gray',
  'cyan',
  'purple',
  'blue',
  'brown',
  'green',
  'red',
  'black'
]

var CMH_STARTER_COLOR_HEX = {
  white: 0xf9fffe,
  orange: 0xf9801d,
  magenta: 0xc74ebd,
  light_blue: 0x3ab3da,
  yellow: 0xfed83d,
  lime: 0x80c71f,
  pink: 0xf38baa,
  gray: 0x474f52,
  light_gray: 0x9d9d97,
  cyan: 0x169c9c,
  purple: 0x8932b8,
  blue: 0x3c44aa,
  brown: 0x835432,
  green: 0x5e7c16,
  red: 0xb02e26,
  black: 0x1d1d21
}

var CMH_FARMERS_DELIGHT_STARTER_SEEDS = [
  'farmersdelight:cabbage_seeds',
  'farmersdelight:tomato_seeds',
  'farmersdelight:rice',
  'farmersdelight:onion'
]

var CMH_MOB_HEAD_DROPS = {
  'minecraft:creeper': 'minecraft:creeper_head',
  'minecraft:zombie': 'minecraft:zombie_head',
  'minecraft:skeleton': 'minecraft:skeleton_skull',
  'minecraft:wither_skeleton': 'minecraft:wither_skeleton_skull'
}

var cmhCommandTarget = player => {
  var name = String(player.username)
  return name.indexOf(' ') === -1 ? name : `"${name.replace(/"/g, '\\"')}"`
}

var cmhStarterColor = level => {
  return CMH_SLEEPING_BAG_COLORS[level.random.nextInt(CMH_SLEEPING_BAG_COLORS.length)]
}

var cmhStarterSleepingBag = color => {
  return `comforts:sleeping_bag_${color}`
}

var cmhStarterChalk = color => {
  return `chalk:${color}_chalk`
}

var cmhStarterBauble = color => {
  return `cmh:trinket_bauble_${color}`
}

var cmhEquipStarterBoots = (server, player, color) => {
  var target = cmhCommandTarget(player)
  server.runCommandSilent(`item replace entity ${target} armor.feet with minecraft:leather_boots{display:{color:${CMH_STARTER_COLOR_HEX[color]}}}`)
}

var cmhStarterCrop = level => {
  return CMH_FARMERS_DELIGHT_STARTER_SEEDS[level.random.nextInt(CMH_FARMERS_DELIGHT_STARTER_SEEDS.length)]
}

PlayerEvents.loggedIn(event => {
  var player = event.player
  if (!player || player.fake) return
  if (player.persistentData.getBoolean(CMH_STARTER_TAG)) return

  var starterColor = cmhStarterColor(player.level)

  player.give(Item.of('minecraft:wooden_sword'))
  player.give(Item.of('minecraft:wooden_pickaxe'))
  player.give(Item.of('minecraft:bread', 6))
  player.give(Item.of('minecraft:torch', 16))
  player.give(Item.of('minecraft:campfire'))
  player.give(Item.of('minecraft:lantern'))
  cmhEquipStarterBoots(event.server, player, starterColor)
  player.give(Item.of(cmhStarterSleepingBag(starterColor)))
  player.give(Item.of(cmhStarterBauble(starterColor)))

  if (CMH_LOADED_MODS.chalk) {
    player.give(Item.of(cmhStarterChalk(starterColor)))
  }

  if (CMH_LOADED_MODS.farmersdelight) {
    player.give(Item.of(cmhStarterCrop(player.level), 2))
  }

  player.persistentData.putBoolean(CMH_STARTER_TAG, true)
})

var cmhIsHealingCampfire = block => {
  if (!block) return false
  var id = String(block.id)
  if (id !== 'minecraft:campfire' && id !== 'minecraft:soul_campfire') return false
  if (String(block.properties.lit) !== 'true') return false
  return String(block.properties.signal_fire) === 'true'
}

var cmhNearHealingCampfire = player => {
  var level = player.level
  var baseX = Math.floor(player.x)
  var baseY = Math.floor(player.y)
  var baseZ = Math.floor(player.z)

  for (var x = baseX - CMH_CAMPFIRE_RADIUS; x <= baseX + CMH_CAMPFIRE_RADIUS; x++) {
    for (var y = baseY - 3; y <= baseY + 3; y++) {
      for (var z = baseZ - CMH_CAMPFIRE_RADIUS; z <= baseZ + CMH_CAMPFIRE_RADIUS; z++) {
        var dx = x + 0.5 - player.x
        var dy = y + 0.5 - player.y
        var dz = z + 0.5 - player.z
        if ((dx * dx) + (dy * dy) + (dz * dz) > CMH_CAMPFIRE_RADIUS_SQ) continue
        if (cmhIsHealingCampfire(level.getBlock(x, y, z))) return true
      }
    }
  }

  return false
}

ServerEvents.tick(event => {
  if (event.server.tickCount % CMH_CAMPFIRE_CHECK_INTERVAL !== 0) return

  event.server.players.forEach(player => {
    if (!player || player.fake) return
    if (!cmhNearHealingCampfire(player)) return

    var target = cmhCommandTarget(player)
    event.server.runCommandSilent(`effect give ${target} minecraft:regeneration 10 0 true`)
  })
})

EntityEvents.death(event => {
  var entity = event.entity
  if (!entity || !event.source || !event.source.player) return

  var drop = CMH_MOB_HEAD_DROPS[String(entity.type)]
  if (!drop) return
  if (entity.level.random.nextInt(100) >= 5) return

  entity.block.popItem(drop)
})

BlockEvents.rightClicked('minecraft:dirt', event => {
  if (!event.player || !event.item || String(event.item.id) !== 'cmh:grass_seeds') return

  event.block.set('minecraft:grass_block')
  if (!event.player.creative) event.item.count--
  event.cancel()
})
