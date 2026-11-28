// priority: 0

// Attrape-reves, porte dans l'emplacement charme d'Accessories :
// - remet a zero le temps sans dormir du porteur : aucun phantom n'apparait pour lui ;
// - annule les degats de phantom sur le porteur (phantoms appeles par d'autres joueurs).
var CMHStats = Java.loadClass('net.minecraft.stats.Stats')

var CMH_DREAMCATCHER_ID = 'cmh:dreamcatcher'
var CMH_DREAMCATCHER_SLOT = 'charm'
var CMH_DREAMCATCHER_INTERVAL = 100

ServerEvents.tick(event => {
  if (event.server.tickCount % CMH_DREAMCATCHER_INTERVAL !== 0) return

  event.server.players.forEach(player => {
    if (!player || player.fake || !player.alive) return
    if (!cmhWearsAccessory(player, CMH_DREAMCATCHER_ID, CMH_DREAMCATCHER_SLOT)) return
    player.resetStat(CMHStats.CUSTOM.get(CMHStats.TIME_SINCE_REST))
  })
})

EntityEvents.hurt('minecraft:player', event => {
  var attacker = event.source ? event.source.actual : null
  if (!attacker || String(attacker.type) !== 'minecraft:phantom') return
  if (!cmhWearsAccessory(event.entity, CMH_DREAMCATCHER_ID, CMH_DREAMCATCHER_SLOT)) return
  event.cancel()
})

ServerEvents.recipes(event => {
  event.shaped(CMH_DREAMCATCHER_ID, [
    ' S ',
    'SMS',
    'F F'
  ], {
    S: 'minecraft:string',
    M: 'minecraft:phantom_membrane',
    F: 'minecraft:feather'
  }).id('cmh:dreamcatcher')
})
