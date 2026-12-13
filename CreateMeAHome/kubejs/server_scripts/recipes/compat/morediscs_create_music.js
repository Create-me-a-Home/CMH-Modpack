// priority: 90

// More Music Discs: the four discs with a mechanical theme are made in the workshop, from brass sheets, a note
// block and the Create part they sing about. The other discs come from chests, mobs and bounties
// (config/morediscs.json, kubejs/data/bountiful/bounty_pools/cmh/*_rews.json).
ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  if (!cmh.has('morediscs') || !cmh.has('create')) return

  var disc = (name, part) => event.shaped(`morediscs:music_disc_${name}`, [
    ' B ',
    'BPB',
    ' N '
  ], {
    B: 'create:brass_sheet',
    P: part,
    N: 'minecraft:note_block'
  }).id(`cmh:synergy/morediscs/${name}`)

  disc('planettech', 'create:precision_mechanism') // Redstonian - Planet Tech
  disc('left_shift', 'create:linked_controller') // beaniefrog - Left Shift
  disc('sound', 'create:steam_whistle') // Someone - SOUND
  disc('reloaded', 'create:electron_tube') // mango unit - Mitosis
})
