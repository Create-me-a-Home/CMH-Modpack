// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('supplementaries')) {
    cmhCreate.deploying('supplementaries:item_shelf', [
      '#minecraft:planks',
      'minecraft:stick'
    ]).id('cmh:synergy/deco/supplementaries/item_shelf_from_deploying')

    cmhCreate.deploying('supplementaries:notice_board', [
      '#minecraft:planks',
      'minecraft:paper'
    ]).id('cmh:synergy/deco/supplementaries/notice_board_from_deploying')

    cmhCreate.deploying('supplementaries:blackboard', [
      '#minecraft:planks',
      'minecraft:black_dye'
    ]).id('cmh:synergy/deco/supplementaries/blackboard_from_deploying')

    cmhCreate.deploying('supplementaries:pedestal', [
      'minecraft:smooth_stone_slab',
      'create:andesite_alloy'
    ]).id('cmh:synergy/deco/supplementaries/pedestal_from_deploying')

    cmhCreate.deploying('supplementaries:jar', [
      'minecraft:glass',
      '#minecraft:wooden_slabs'
    ]).id('cmh:synergy/deco/supplementaries/jar_from_deploying_cork')

    cmhCreate.deploying('supplementaries:turn_table', [
      'minecraft:jukebox',
      'create:shaft'
    ]).id('cmh:synergy/deco/supplementaries/turn_table_from_deploying_shaft')
  }
})
