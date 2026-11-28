// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('sophisticatedbackpacks')) {
    event.remove({ output: 'sophisticatedbackpacks:advanced_magnet_upgrade' })
    event.remove({ output: 'sophisticatedbackpacks:advanced_pickup_upgrade' })

    event.shaped('sophisticatedbackpacks:advanced_magnet_upgrade', [
      'RMR',
      'BUB',
      'RPR'
    ], {
      R: 'minecraft:redstone',
      M: 'minecraft:lodestone',
      B: 'create:brass_ingot',
      U: 'sophisticatedbackpacks:magnet_upgrade',
      P: 'create:precision_mechanism'
    }).id('cmh:synergy/storage/advanced_magnet_upgrade')

    event.shaped('sophisticatedbackpacks:advanced_pickup_upgrade', [
      'RCR',
      'BUB',
      'RPR'
    ], {
      R: 'minecraft:redstone',
      C: 'create:chute',
      B: 'create:brass_ingot',
      U: 'sophisticatedbackpacks:pickup_upgrade',
      P: 'create:precision_mechanism'
    }).id('cmh:synergy/storage/advanced_pickup_upgrade')

  }
})
