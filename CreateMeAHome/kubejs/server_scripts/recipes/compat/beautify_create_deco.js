// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('beautify')) {
    var blindWoods = [
      'oak',
      'spruce',
      'birch',
      'jungle',
      'acacia',
      'dark_oak',
      'mangrove',
      'cherry',
      'crimson',
      'warped'
    ]

    blindWoods.forEach(wood => {
      cmhCreate.cutting(`beautify:${wood}_blinds`, [
        `minecraft:${wood}_trapdoor`
      ]).id(`cmh:synergy/deco/beautify/${wood}_blinds_from_sawing_trapdoor`)

      cmhCreate.deploying(`beautify:${wood}_picture_frame`, [
        `minecraft:${wood}_planks`,
        'minecraft:paper'
      ]).id(`cmh:synergy/deco/beautify/${wood}_picture_frame_from_deploying`)
    })

    cmhCreate.deploying('beautify:iron_blinds', [
      'minecraft:iron_bars',
      'create:iron_sheet'
    ]).id('cmh:synergy/deco/beautify/iron_blinds_from_deploying')

    cmhCreate.deploying('beautify:quartz_picture_frame', [
      'minecraft:quartz_block',
      'minecraft:paper'
    ]).id('cmh:synergy/deco/beautify/quartz_picture_frame_from_deploying')

    cmhCreate.deploying('beautify:hanging_pot', [
      'minecraft:flower_pot',
      'minecraft:chain'
    ]).id('cmh:synergy/deco/beautify/hanging_pot_from_deploying_chain')

    cmhCreate.deploying('beautify:lamp_jar', [
      'minecraft:glass_bottle',
      'minecraft:torch'
    ]).id('cmh:synergy/deco/beautify/lamp_jar_from_deploying_torch')

    cmhCreate.deploying('beautify:lamp_light_bulb', [
      'minecraft:glass',
      'create:electron_tube'
    ]).id('cmh:synergy/deco/beautify/lamp_light_bulb_from_deploying_tube')

    cmhCreate.deploying('beautify:lamp_bamboo', [
      'minecraft:bamboo',
      'minecraft:torch'
    ]).id('cmh:synergy/deco/beautify/bamboo_lamp_from_deploying_torch')
  }
})
