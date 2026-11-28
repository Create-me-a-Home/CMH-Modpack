// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('xercapaint')) {
    cmhCreate.deploying('xercapaint:item_canvas', [
      '#minecraft:wool',
      'minecraft:stick'
    ]).id('cmh:synergy/deco/joy_of_painting/canvas_from_deploying')

    cmhCreate.deploying('xercapaint:item_canvas_large', [
      'xercapaint:item_canvas',
      '#minecraft:wool'
    ]).id('cmh:synergy/deco/joy_of_painting/large_canvas_from_deploying')

    cmhCreate.deploying('xercapaint:item_canvas_tall', [
      'xercapaint:item_canvas',
      'minecraft:stick'
    ]).id('cmh:synergy/deco/joy_of_painting/tall_canvas_from_deploying')

    cmhCreate.deploying('xercapaint:item_canvas_long', [
      'xercapaint:item_canvas',
      'minecraft:stick'
    ]).id('cmh:synergy/deco/joy_of_painting/long_canvas_from_deploying')

    cmhCreate.deploying('xercapaint:item_easel', [
      '#minecraft:planks',
      'create:shaft'
    ]).id('cmh:synergy/deco/joy_of_painting/easel_from_deploying')
  }
})
