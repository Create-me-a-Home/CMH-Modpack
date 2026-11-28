// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('fetzisdisplays')) {
    var displayWoods = [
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

    displayWoods.forEach(wood => {
      cmhCreate.deploying(`fetzisdisplays:${wood}_vertical_wall_holder`, [
        `minecraft:${wood}_planks`,
        'minecraft:stick'
      ]).id(`cmh:synergy/deco/fetzisdisplays/${wood}_vertical_wall_holder_from_deploying`)

      cmhCreate.deploying(`fetzisdisplays:${wood}_horizontal_wall_holder`, [
        `fetzisdisplays:${wood}_vertical_wall_holder`,
        `minecraft:${wood}_slab`
      ]).id(`cmh:synergy/deco/fetzisdisplays/${wood}_horizontal_wall_holder_from_deploying`)

      cmhCreate.deploying(`fetzisdisplays:katana_stand_${wood}`, [
        `minecraft:${wood}_slab`,
        'create:shaft'
      ]).id(`cmh:synergy/deco/fetzisdisplays/${wood}_katana_stand_from_deploying`)
    })
  }
})
