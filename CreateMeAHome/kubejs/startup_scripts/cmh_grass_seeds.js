// priority: 80

StartupEvents.registry('item', event => {
  event.create('cmh:grass_seeds')
    .displayName(Text.translate('item.cmh.grass_seeds'))
    .texture('minecraft:item/wheat_seeds')

  var baubleColors = [
    ['white', 'blanche'],
    ['orange', 'orange'],
    ['magenta', 'magenta'],
    ['light_blue', 'bleu clair'],
    ['yellow', 'jaune'],
    ['lime', 'vert clair'],
    ['pink', 'rose'],
    ['gray', 'grise'],
    ['light_gray', 'gris clair'],
    ['cyan', 'cyan'],
    ['purple', 'violette'],
    ['blue', 'bleue'],
    ['brown', 'brune'],
    ['green', 'verte'],
    ['red', 'rouge'],
    ['black', 'noire']
  ]

  baubleColors.forEach(color => {
    event.create(`cmh:trinket_bauble_${color[0]}`)
      .displayName(Text.translate(`item.cmh.trinket_bauble_${color[0]}`))
      .texture(`cmh:item/trinket_bauble`)
      .glow(false)
      .maxStackSize(1)
      .tooltip(Text.translate('tooltip.cmh.trinket_bauble').gray())
      // Collier uniquement : la regeneration (server_scripts/events/cmh_bauble_regen.js) exige l'emplacement necklace.
      .tag('accessories:necklace')
  })

  // Charme anti-phantoms : voir server_scripts/events/cmh_dreamcatcher.js.
  event.create('cmh:dreamcatcher')
    .displayName(Text.translate('item.cmh.dreamcatcher'))
    .texture('cmh:item/dreamcatcher')
    .maxStackSize(1)
    .tooltip(Text.translate('tooltip.cmh.dreamcatcher').gray())
    .tag('accessories:charm')

  // Accessoires du pack : effets dans server_scripts/events/cmh_baubles_extra.js.
  var extraBaubles = [
    ['wanderer_anklet', 'anklet'],
    ['ferryman_ring', 'ring'],
    ['builder_gloves', 'hand']
  ]
  extraBaubles.forEach(bauble => {
    event.create(`cmh:${bauble[0]}`)
      .displayName(Text.translate(`item.cmh.${bauble[0]}`))
      .texture(`cmh:item/${bauble[0]}`)
      .maxStackSize(1)
      .tooltip(Text.translate(`tooltip.cmh.${bauble[0]}`).gray())
      .tag(`accessories:${bauble[1]}`)
  })
})
