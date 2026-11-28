// priority: 0

// Accessoires du pack (emplacements distincts, cumulables avec le collier et l'attrape-reves).
// Effets courts rafraichis toutes les 40 ticks : ils s'arretent ~1 s apres avoir retire l'objet.
var CMH_EXTRA_BAUBLE_INTERVAL = 40
var CMH_EXTRA_BAUBLE_DURATION = 60

var cmhOnPath = player => {
  // Le dirt path fait 15/16 de bloc : les pieds du joueur sont dans le bloc lui-meme.
  var feet = player.block
  return String(feet.id).indexOf('path') !== -1 || String(feet.down.id).indexOf('path') !== -1
}

var CMH_EXTRA_BAUBLES = [
  { id: 'cmh:wanderer_anklet', slot: 'anklet', effect: 'minecraft:speed', active: cmhOnPath },
  { id: 'cmh:ferryman_ring', slot: 'ring', effect: 'minecraft:dolphins_grace', active: player => player.isInWater() },
  { id: 'cmh:builder_gloves', slot: 'hand', effect: 'minecraft:haste', active: player => true }
]

ServerEvents.tick(event => {
  if (event.server.tickCount % CMH_EXTRA_BAUBLE_INTERVAL !== 0) return

  event.server.players.forEach(player => {
    if (!player || player.fake || !player.alive) return
    CMH_EXTRA_BAUBLES.forEach(bauble => {
      if (!bauble.active(player)) return
      if (!cmhWearsAccessory(player, bauble.id, bauble.slot)) return
      player.potionEffects.add(bauble.effect, CMH_EXTRA_BAUBLE_DURATION, 0, true, false)
    })
  })
})

ServerEvents.recipes(event => {
  event.shaped('cmh:wanderer_anklet', [
    'LSL',
    'R R'
  ], {
    L: 'minecraft:leather',
    S: 'minecraft:string',
    R: 'minecraft:rabbit_hide'
  }).id('cmh:wanderer_anklet')

  event.shaped('cmh:ferryman_ring', [
    ' P ',
    'C C',
    ' C '
  ], {
    P: 'minecraft:prismarine_shard',
    C: 'minecraft:copper_ingot'
  }).id('cmh:ferryman_ring')

  event.shaped('cmh:builder_gloves', [
    'L L',
    'A A'
  ], {
    L: 'minecraft:leather',
    A: 'create:andesite_alloy'
  }).id('cmh:builder_gloves')
})
