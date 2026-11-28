// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('brewery')) {
    event.remove({ output: 'brewery:beer_mug' })

    cmhCreate.cutting('8x brewery:beer_mug', [
      '#minecraft:planks'
    ]).id('cmh:synergy/food/beer_mugs_from_sawing_planks')
  }
})
