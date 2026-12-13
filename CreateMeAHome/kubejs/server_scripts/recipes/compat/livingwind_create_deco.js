// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has

  // The redstone windmill is crafted from this windmill, so it is gated too.
  if (has('create') && has('livingwind')) {
    event.remove({ output: 'livingwind:windmill' })

    event.shaped('livingwind:windmill', [
      'PPP',
      'ISI',
      ' I '
    ], {
      P: 'minecraft:oak_planks',
      I: 'create:iron_sheet',
      S: 'create:shaft'
    }).id('cmh:synergy/deco/livingwind/windmill_from_shaft')
  }
})
