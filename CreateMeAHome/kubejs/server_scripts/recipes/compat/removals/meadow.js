// priority: 100

ServerEvents.recipes(event => {
  [
    'meadow:limestone_bricks_stairs'
  ].forEach(id => event.remove({ id: id }))
})
