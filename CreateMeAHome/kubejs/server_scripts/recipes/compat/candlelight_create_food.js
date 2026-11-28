// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('candlelight')) {
    cmhCreate.mixing('candlelight:dough', [
      'minecraft:wheat',
      'minecraft:wheat',
      Fluid.of('minecraft:water', 250)
    ]).id('cmh:synergy/food/candlelight_dough_from_mixing_wheat')
  }
})
