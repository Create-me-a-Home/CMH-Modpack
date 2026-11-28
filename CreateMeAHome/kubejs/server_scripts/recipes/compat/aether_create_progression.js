// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('aether')) {
    event.remove({ output: 'aether:altar' })
    event.remove({ output: 'aether:nature_staff' })

    event.shaped('aether:altar', [
      'HEH',
      'HZH',
      'HBH'
    ], {
      H: 'aether:holystone',
      E: 'create:electron_tube',
      Z: '#aether:gems/zanite',
      B: 'create:brass_sheet'
    }).id('cmh:synergy/progression/aether_altar_from_create_parts')

    event.shaped('aether:nature_staff', [
      'Z',
      'B',
      '/'
    ], {
      Z: '#aether:gems/zanite',
      B: 'create:brass_sheet',
      '/': '#aether:skyroot_stick'
    }).id('cmh:synergy/progression/aether_nature_staff_from_brass_sheet')
  }
})
