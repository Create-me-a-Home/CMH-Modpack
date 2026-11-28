// priority: 100

ServerEvents.recipes(event => {
  [
    'endersdelight:twisted_cereal_wood'
  ].forEach(id => event.remove({ id: id }))
})
