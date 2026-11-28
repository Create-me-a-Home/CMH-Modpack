// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('smallships') && has('create_ironworks')) {
    event.remove({ output: 'smallships:cannon' })

    event.shaped('smallships:cannon', [
      '  S',
      'BBB',
      'LL '
    ], {
      S: 'minecraft:string',
      B: 'create_ironworks:steel_block',
      L: '#minecraft:logs'
    }).id('cmh:synergy/transport/smallships_cannon_from_steel_blocks')
  }
})
