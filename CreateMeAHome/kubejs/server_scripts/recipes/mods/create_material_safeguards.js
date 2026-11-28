// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create')) {
    event.shapeless('2x minecraft:andesite', [
      'minecraft:cobblestone',
      'minecraft:cobblestone',
      'minecraft:gravel',
      'minecraft:gravel'
    ]).id('cmh:material_safeguards/andesite_from_cobble_and_gravel')
  }
})
