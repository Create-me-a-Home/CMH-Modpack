// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('meadow')) {
    event.remove({ output: 'meadow:cheese_form' })

    event.shaped('meadow:cheese_form', [
      ' S ',
      'ASA',
      'SSS'
    ], {
      S: '#minecraft:wooden_slabs',
      A: 'create:andesite_alloy'
    }).id('cmh:synergy/food/cheese_form_from_andesite_alloy')

    cmhCreate.cutting('4x meadow:piece_of_cheese', [
      'meadow:cheese_block'
    ]).id('cmh:synergy/food/piece_of_cheese_from_sawing_block')

    cmhCreate.compacting('meadow:cheese_block', [
      '4x meadow:piece_of_cheese'
    ]).id('cmh:synergy/food/cheese_block_from_compacting_pieces')
  }
})
