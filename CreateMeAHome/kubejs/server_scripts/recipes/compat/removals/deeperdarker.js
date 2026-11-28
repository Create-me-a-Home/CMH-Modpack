// priority: 100

ServerEvents.recipes(event => {
  [
    'deeperdarker:resonarium_axe_smithing',
    'deeperdarker:resonarium_boots_smithing',
    'deeperdarker:resonarium_chestplate_smithing',
    'deeperdarker:resonarium_helmet_smithing',
    'deeperdarker:resonarium_hoe_smithing',
    'deeperdarker:resonarium_leggings_smithing',
    'deeperdarker:resonarium_pickaxe_smithing',
    'deeperdarker:resonarium_shovel_smithing',
    'deeperdarker:resonarium_sword_smithing'
  ].forEach(id => event.remove({ id: id }))
})
