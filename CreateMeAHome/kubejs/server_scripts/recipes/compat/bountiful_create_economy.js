// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('bountiful')) {
    event.remove({ output: 'bountiful:bountyboard' })
    event.remove({ output: 'bountiful:decree' })

    event.shaped('bountiful:bountyboard', [
      'PLP',
      'ADA',
      'PGP'
    ], {
      P: '#minecraft:planks',
      L: '#minecraft:logs',
      A: 'minecraft:paper',
      D: 'create:display_board',
      G: 'create:golden_sheet'
    }).id('cmh:synergy/economy/bountyboard_from_display_board')

    event.shaped('bountiful:decree', [
      'PS ',
      'SGS',
      'DSP'
    ], {
      P: 'minecraft:paper',
      S: 'minecraft:stick',
      G: 'create:brass_sheet',
      D: 'minecraft:purple_dye'
    }).id('cmh:synergy/economy/decree_from_brass_sheet')
  }
})
