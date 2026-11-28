// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('deeperdarker')) {
    event.remove({ output: 'deeperdarker:reinforced_echo_shard' })
    event.remove({ output: 'deeperdarker:sonorous_staff' })

    event.shaped('deeperdarker:reinforced_echo_shard', [
      'PCP',
      'CEC',
      'PBP'
    ], {
      P: 'minecraft:phantom_membrane',
      C: 'deeperdarker:warden_carapace',
      E: 'minecraft:echo_shard',
      B: 'create:brass_sheet'
    }).id('cmh:synergy/progression/reinforced_echo_shard_from_brass_sheet')

    event.shaped('deeperdarker:sonorous_staff', [
      ' CH',
      'PBC',
      'B  '
    ], {
      B: 'deeperdarker:sculk_bone',
      C: 'deeperdarker:soul_crystal',
      H: 'deeperdarker:heart_of_the_deep',
      P: 'create:precision_mechanism'
    }).id('cmh:synergy/progression/sonorous_staff_from_precision_mechanism')
  }
})
