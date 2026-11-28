// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('herbalbrews')) {
    cmhCreate.milling('herbalbrews:coffee_beans', [
      'herbalbrews:wild_coffee_plant'
    ]).id('cmh:synergy/food/coffee_beans_from_milling_wild_coffee')

    cmhCreate.mixing('herbalbrews:coffee', [
      'herbalbrews:coffee_beans',
      Fluid.of('minecraft:water', 250)
    ]).heated().id('cmh:synergy/food/coffee_from_heated_mixing')

    cmhCreate.mixing('herbalbrews:green_tea', [
      'herbalbrews:dried_green_tea',
      Fluid.of('minecraft:water', 250)
    ]).heated().id('cmh:synergy/food/green_tea_from_heated_mixing')

    cmhCreate.mixing('herbalbrews:black_tea', [
      'herbalbrews:dried_black_tea',
      Fluid.of('minecraft:water', 250)
    ]).heated().id('cmh:synergy/food/black_tea_from_heated_mixing')
  }
})
