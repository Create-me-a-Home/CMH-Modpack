// priority: 100

ServerEvents.recipes(event => {
  [
    'incendium:upgrade_elytra'
  ].forEach(id => event.remove({ id: id }))
})
