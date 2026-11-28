// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('sophisticatedbackpacks') && has('sophisticatedstorage')) {
    event.shapeless('sophisticatedstorage:advanced_magnet_upgrade', [
      'sophisticatedbackpacks:advanced_magnet_upgrade'
    ]).id('cmh:synergy/storage/storage_advanced_magnet_from_backpack')

    event.shapeless('sophisticatedbackpacks:advanced_magnet_upgrade', [
      'sophisticatedstorage:advanced_magnet_upgrade'
    ]).id('cmh:synergy/storage/backpack_advanced_magnet_from_storage')

    event.shapeless('sophisticatedstorage:advanced_pickup_upgrade', [
      'sophisticatedbackpacks:advanced_pickup_upgrade'
    ]).id('cmh:synergy/storage/storage_advanced_pickup_from_backpack')

    event.shapeless('sophisticatedbackpacks:advanced_pickup_upgrade', [
      'sophisticatedstorage:advanced_pickup_upgrade'
    ]).id('cmh:synergy/storage/backpack_advanced_pickup_from_storage')

    event.shapeless('sophisticatedbackpacks:advanced_compacting_upgrade', [
      'sophisticatedstorage:advanced_compacting_upgrade'
    ]).id('cmh:synergy/storage/backpack_advanced_compacting_from_storage')

    event.shapeless('sophisticatedstorage:advanced_compacting_upgrade', [
      'sophisticatedbackpacks:advanced_compacting_upgrade'
    ]).id('cmh:synergy/storage/storage_advanced_compacting_from_backpack')
  }
})
