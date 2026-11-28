// priority: 80

// Cache des mods chargés pour éviter les appels répétés
const CMH_SEASONAL_LOADED_MODS = {
  sereneseasons: Platform.isLoaded('sereneseasons')
}

var CMHSeasonHelper = Java.loadClass('sereneseasons.api.season.SeasonHelper')

var CMH_RAIN_GROWTH_BLOCKS = [
  '#minecraft:crops',
  'vinery:red_grape_bush',
  'vinery:white_grape_bush',
  'vinery:jungle_grape_bush_red',
  'vinery:jungle_grape_bush_white',
  'vinery:savanna_grape_bush_red',
  'vinery:savanna_grape_bush_white',
  'vinery:taiga_grape_bush_red',
  'vinery:taiga_grape_bush_white'
]

var CMH_WINTER_FORAGE = [
  'minecraft:sweet_berries',
  'minecraft:glow_berries',
  'minecraft:beetroot_seeds',
  'minecraft:string'
]

var CMH_CROP_MAX_AGE = {
  'farmersdelight:budding_tomatoes': 4,
  'farmersdelight:rice': 3,
  'farmersdelight:rice_panicles': 3,
  'farmersdelight:tomatoes': 3,
  'farm_and_charm:barley_crop': 4,
  'farm_and_charm:corn_crop': 4,
  'farm_and_charm:lettuce_crop': 3,
  'farm_and_charm:oat_crop': 5,
  'farm_and_charm:onion_crop': 4,
  'farm_and_charm:strawberry_crop': 5,
  'farm_and_charm:tomato_crop': 4,
  'herbalbrews:coffee_plant': 3,
  'herbalbrews:rooibos_plant': 3,
  'herbalbrews:tea_plant': 3,
  'herbalbrews:yerba_mate_plant': 3,
  'vinery:red_grape_bush': 3,
  'vinery:white_grape_bush': 3,
  'vinery:jungle_grape_bush_red': 3,
  'vinery:jungle_grape_bush_white': 3,
  'vinery:savanna_grape_bush_red': 3,
  'vinery:savanna_grape_bush_white': 3,
  'vinery:taiga_grape_bush_red': 3,
  'vinery:taiga_grape_bush_white': 3
}

var cmhSeasonName = level => {
  if (!CMH_SEASONAL_LOADED_MODS.sereneseasons) return 'none'

  try {
    return String(CMHSeasonHelper.getSeasonState(level).getSeason()).toLowerCase()
  } catch (error) {
    return 'unknown'
  }
}

var cmhIsWinter = level => cmhSeasonName(level).indexOf('winter') !== -1
var cmhIsGrowingWeather = level => {
  var season = cmhSeasonName(level)
  return level.isRaining() && season !== 'winter'
}

var cmhTryAdvanceAge = block => {
  var age = block.properties.age
  if (age == null) return false

  var currentAge = Number(age)
  var maxAge = CMH_CROP_MAX_AGE[String(block.id)] || 7
  if (!Number.isFinite(currentAge) || currentAge >= maxAge) return false

  block.set(block.id, { age: String(currentAge + 1) })
  return true
}

// KubeJS 1.20.1 in this pack does not expose BlockEvents.randomTick.
// Keep the season script load-safe; revisit rain growth with a verified event API.

BlockEvents.broken(event => {
  if (!CMH_SEASONAL_LOADED_MODS.sereneseasons) return
  if (!event.player || event.player.fake) return
  if (!cmhIsWinter(event.level)) return
  if (event.level.random.nextInt(18) !== 0) return

  var blockId = String(event.block.id)
  if (blockId !== 'minecraft:snow' && blockId !== 'minecraft:snow_block' && blockId.indexOf('leaves') === -1) return

  var reward = CMH_WINTER_FORAGE[event.level.random.nextInt(CMH_WINTER_FORAGE.length)]
  event.block.popItem(reward)
})

// Cache des joueurs
let CMH_PLAYER_CACHE = []
ServerEvents.tick(event => {
  if (!CMH_SEASONAL_LOADED_MODS.sereneseasons) return
  if (event.server.tickCount % 1200 !== 0) return

  // Met à jour le cache seulement si nécessaire
  if (event.server.tickCount % 2400 === 0) {
    CMH_PLAYER_CACHE = []
    var players = event.server.players.iterator()
    while (players.hasNext()) {
      CMH_PLAYER_CACHE.push(players.next())
    }
  }

  CMH_PLAYER_CACHE.forEach(player => {
    var level = player.level
    var season = cmhSeasonName(level)
    var playerName = player.username

    if (level.isRaining() && season !== 'winter') {
      event.server.runCommandSilent(`execute at ${playerName} if entity @e[type=minecraft:villager,distance=..32,limit=1] run playsound minecraft:weather.rain ambient ${playerName} ~ ~ ~ 0.18 1.4`)
      event.server.runCommandSilent(`execute at ${playerName} if entity @e[type=minecraft:villager,distance=..32,limit=1] run particle minecraft:happy_villager ~ ~1 ~ 0.8 0.4 0.8 0.01 8 normal ${playerName}`)
    }

    if (season === 'winter') {
      event.server.runCommandSilent(`execute at ${playerName} if entity @e[type=minecraft:villager,distance=..32,limit=1] run playsound minecraft:block.amethyst_block.chime ambient ${playerName} ~ ~ ~ 0.12 0.7`)
      event.server.runCommandSilent(`execute at ${playerName} if entity @e[type=minecraft:villager,distance=..32,limit=1] run particle minecraft:snowflake ~ ~1 ~ 1.2 0.6 1.2 0.01 10 normal ${playerName}`)
    }
  })
})
