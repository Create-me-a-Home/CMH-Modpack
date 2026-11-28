// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('shutter')) {
    var shutterWoods = [
      'oak',
      'spruce',
      'birch',
      'jungle',
      'acacia',
      'dark_oak',
      'mangrove',
      'cherry',
      'bamboo',
      'crimson',
      'warped'
    ]

    shutterWoods.forEach(wood => {
      cmhCreate.cutting(`2x shutter:${wood}_shutter`, [
        `minecraft:${wood}_trapdoor`
      ]).id(`cmh:synergy/deco/${wood}_shutter_from_sawing_trapdoor`)
    })

    cmhCreate.cutting('2x shutter:cypress_shutter', [
      '#minecraft:planks'
    ]).id('cmh:synergy/deco/cypress_shutter_from_sawing_planks')

    cmhCreate.cutting('2x shutter:muddy_oak_shutter', [
      '#minecraft:planks'
    ]).id('cmh:synergy/deco/muddy_oak_shutter_from_sawing_planks')
  }
})
