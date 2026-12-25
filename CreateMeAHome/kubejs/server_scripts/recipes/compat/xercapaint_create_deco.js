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

    // A slab, not a stick: the deployer keeps only one recipe per input pair, so the tall canvas would win.
    cmhCreate.deploying('xercapaint:item_canvas_long', [
      'xercapaint:item_canvas',
      '#minecraft:wooden_slabs'
    ]).id('cmh:synergy/deco/joy_of_painting/long_canvas_from_deploying')

    // Joy of Painting 3.0 sizes (item_canvas_<width>x<height>): mechanical crafters lay out plain canvases in the
    // shape of the painting, one canvas per block.
    var canvasSizes = [[3, 2], [2, 3], [3, 3], [4, 2], [2, 4], [4, 3], [3, 4], [4, 4]]
    canvasSizes.forEach(size => {
      var row = new Array(size[0] + 1).join('C')
      var pattern = []
      for (var i = 0; i < size[1]; i++) pattern.push(row)
      cmhCreate.mechanical_crafting(`xercapaint:item_canvas_${size[0]}x${size[1]}`, pattern, {
        C: 'xercapaint:item_canvas'
      }).id(`cmh:synergy/deco/joy_of_painting/canvas_${size[0]}x${size[1]}_from_mechanical_crafting`)
    })

    cmhCreate.deploying('xercapaint:item_easel', [
      '#minecraft:planks',
      'create:shaft'
    ]).id('cmh:synergy/deco/joy_of_painting/easel_from_deploying')
  }
})
