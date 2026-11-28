// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('farm_and_charm')) {
    cmhCreate.milling('2x farm_and_charm:flour', [
      'minecraft:wheat'
    ]).id('cmh:synergy/food/farm_and_charm_flour_from_milling_wheat')

    cmhCreate.mixing('farm_and_charm:dough', [
      'farm_and_charm:flour',
      Fluid.of('minecraft:water', 250)
    ]).id('cmh:synergy/food/farm_and_charm_dough_from_mixing_flour')

    cmhCreate.mixing('farm_and_charm:raw_pasta', [
      'farm_and_charm:dough',
      'minecraft:egg'
    ]).id('cmh:synergy/food/farm_and_charm_raw_pasta_from_mixing_dough')

    cmhCreate.compacting('farm_and_charm:tomato_bag', [
      '9x farm_and_charm:tomato'
    ]).id('cmh:synergy/food/tomato_bag_from_compacting_tomatoes')

    cmhCreate.compacting('farm_and_charm:onion_bag', [
      '9x farm_and_charm:onion'
    ]).id('cmh:synergy/food/onion_bag_from_compacting_onions')
  }
})
