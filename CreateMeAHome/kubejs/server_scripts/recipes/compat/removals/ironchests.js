// priority: 100

ServerEvents.recipes(event => {
  [
    'ironchests:netherite_barrel',
    'ironchests:netherite_chest',
    'ironchests:netherite_upgrade'
  ].forEach(id => event.remove({ id: id }))
})
