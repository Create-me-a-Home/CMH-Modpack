// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('sophisticatedstorage')) {
    event.remove({ output: 'sophisticatedstorage:advanced_magnet_upgrade' })
    event.remove({ output: 'sophisticatedstorage:advanced_pickup_upgrade' })
    event.remove({ output: 'sophisticatedstorage:advanced_compacting_upgrade' })

    event.shaped('sophisticatedstorage:advanced_magnet_upgrade', [
      'RMR',
      'BUB',
      'RPR'
    ], {
      R: 'minecraft:redstone',
      M: 'minecraft:lodestone',
      B: 'create:brass_ingot',
      U: 'sophisticatedstorage:magnet_upgrade',
      P: 'create:precision_mechanism'
    }).id('cmh:synergy/storage/storage_advanced_magnet_upgrade')

    event.shaped('sophisticatedstorage:advanced_pickup_upgrade', [
      'RCR',
      'BUB',
      'RPR'
    ], {
      R: 'minecraft:redstone',
      C: 'create:chute',
      B: 'create:brass_ingot',
      U: 'sophisticatedstorage:pickup_upgrade',
      P: 'create:precision_mechanism'
    }).id('cmh:synergy/storage/storage_advanced_pickup_upgrade')

    event.shaped('sophisticatedstorage:advanced_compacting_upgrade', [
      'RPR',
      'BUB',
      'RCR'
    ], {
      R: 'minecraft:redstone',
      P: 'create:mechanical_press',
      B: 'create:brass_ingot',
      U: 'sophisticatedstorage:compacting_upgrade',
      C: 'create:precision_mechanism'
    }).id('cmh:synergy/storage/advanced_compacting_upgrade')

  }
})
