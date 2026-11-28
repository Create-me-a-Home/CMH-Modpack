// priority: 0

// Collier du starter kit : regeneration conditionnee a la lumiere, portee dans l'emplacement collier d'Accessories.
// Reperes : beacon Regen I = 1 PV / 50 ticks ; regeneration naturelle (faim >= 18) = 1 PV / 80 ticks.
// La lumiere utilisee inclut l'assombrissement du ciel : nuit a decouvert ~4, torche proche ~13, plein jour 15.
var CMHAccessoriesCapability = Java.loadClass('io.wispforest.accessories.api.AccessoriesCapability')

var CMH_BAUBLE_PREFIX = 'cmh:trinket_bauble_'
var CMH_BAUBLE_SLOT = 'necklace'
var CMH_BAUBLE_BRIGHT_LIGHT = 12 // 1 PV / 60 ticks
var CMH_BAUBLE_DIM_LIGHT = 8 // 1 PV / 120 ticks ; en dessous, rien
var CMH_BAUBLE_INTERVAL = 60

var cmhBaubleHealInterval = light => {
  if (light >= CMH_BAUBLE_BRIGHT_LIGHT) return CMH_BAUBLE_INTERVAL
  if (light >= CMH_BAUBLE_DIM_LIGHT) return CMH_BAUBLE_INTERVAL * 2
  return 0
}

// Partage avec cmh_dreamcatcher.js : vrai si un objet dont l'id commence par idPrefix est porte dans slotName.
var cmhWearsAccessory = (player, idPrefix, slotName) => {
  var capability = CMHAccessoriesCapability.get(player)
  if (!capability) return false
  var equipped = capability.getEquipped(stack => String(stack.id).startsWith(idPrefix))
  for (var i = 0; i < equipped.size(); i++) {
    if (String(equipped.get(i).reference().slotName()) === slotName) return true
  }
  return false
}

ServerEvents.tick(event => {
  var tick = event.server.tickCount
  if (tick % CMH_BAUBLE_INTERVAL !== 0) return

  event.server.players.forEach(player => {
    if (!player || player.fake || !player.alive) return
    if (player.health >= player.maxHealth) return
    var interval = cmhBaubleHealInterval(player.block.light)
    if (interval === 0 || tick % interval !== 0) return
    if (!cmhWearsAccessory(player, CMH_BAUBLE_PREFIX, CMH_BAUBLE_SLOT)) return
    player.heal(1)
  })
})
