// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('trashcans')) {
    event.remove({ output: 'trashcans:item_trash_can' })
    event.remove({ output: 'trashcans:liquid_trash_can' })
    event.remove({ output: 'trashcans:energy_trash_can' })
    event.remove({ output: 'trashcans:ultimate_trash_can' })

    event.shaped('trashcans:item_trash_can', [
      'SSS',
      'BCB',
      'BBB'
    ], {
      S: 'minecraft:stone',
      B: 'minecraft:cobblestone',
      C: 'create:chute'
    }).id('cmh:synergy/storage/item_trash_can_from_chute')

    event.shaped('trashcans:liquid_trash_can', [
      'SSS',
      'BTB',
      'BBB'
    ], {
      S: 'minecraft:stone',
      B: 'minecraft:cobblestone',
      T: 'create:fluid_tank'
    }).id('cmh:synergy/storage/liquid_trash_can_from_fluid_tank')

    event.shaped('trashcans:energy_trash_can', [
      'SSS',
      'BEB',
      'BBB'
    ], {
      S: 'minecraft:stone',
      B: 'minecraft:cobblestone',
      E: 'create:electron_tube'
    }).id('cmh:synergy/storage/energy_trash_can_from_electron_tube')

    event.shapeless('trashcans:ultimate_trash_can', [
      'trashcans:item_trash_can',
      'trashcans:liquid_trash_can',
      'trashcans:energy_trash_can',
      'create:precision_mechanism'
    ]).id('cmh:synergy/storage/ultimate_trash_can_from_precision_mechanism')
  }
})
