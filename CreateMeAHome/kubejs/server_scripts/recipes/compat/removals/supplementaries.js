// priority: 100

ServerEvents.recipes(event => {
  [
    'supplementaries:integration/ash_bricks_fd',
    'supplementaries:integration/lapis_bricks_fd'
  ].forEach(id => event.remove({ id: id }))
})
