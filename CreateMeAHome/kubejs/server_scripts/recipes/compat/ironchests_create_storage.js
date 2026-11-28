// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('ironchests')) {
    event.remove({ output: 'ironchests:iron_chest_upgrade' })
    event.remove({ output: 'ironchests:gold_chest_upgrade' })
    event.remove({ output: 'ironchests:diamond_chest_upgrade' })
    event.remove({ output: 'ironchests:key' })
    event.remove({ output: 'ironchests:lock' })

    event.shaped('ironchests:iron_chest_upgrade', [
      'SSS',
      'SBS',
      'SSS'
    ], {
      S: 'create:iron_sheet',
      B: 'ironchests:blank_chest_upgrade'
    }).id('cmh:synergy/storage/iron_chest_upgrade_from_iron_sheets')

    event.shaped('ironchests:gold_chest_upgrade', [
      'SSS',
      'SBS',
      'SSS'
    ], {
      S: 'create:golden_sheet',
      B: 'ironchests:blank_chest_upgrade'
    }).id('cmh:synergy/storage/gold_chest_upgrade_from_golden_sheets')

    event.shaped('ironchests:diamond_chest_upgrade', [
      'GDG',
      'DBD',
      'GDG'
    ], {
      G: 'create:golden_sheet',
      D: 'minecraft:diamond',
      B: 'ironchests:blank_chest_upgrade'
    }).id('cmh:synergy/storage/diamond_chest_upgrade_from_create_sheets')

    cmhCreate.deploying('ironchests:key', [
      'create:iron_sheet',
      'minecraft:iron_nugget'
    ]).id('cmh:synergy/storage/ironchests_key_from_deploying_nugget')

    cmhCreate.deploying('ironchests:lock', [
      'create:golden_sheet',
      'minecraft:gold_nugget'
    ]).id('cmh:synergy/storage/ironchests_lock_from_deploying_nugget')
  }
})
