// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('bakery')) {
    cmhCreate.mixing('bakery:dough', [
      'minecraft:wheat',
      'minecraft:wheat',
      Fluid.of('minecraft:water', 250)
    ]).id('cmh:synergy/food/bakery_dough_from_mixing_wheat')

    cmhCreate.pressing('bakery:apple_jam', [
      'minecraft:apple'
    ]).id('cmh:synergy/food/apple_jam_from_pressing_apple')
  }
})
