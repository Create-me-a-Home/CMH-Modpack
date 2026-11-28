// priority: 100

ServerEvents.recipes(event => {
  [
    'farmersdelightrefabricated:emptying/beetroot_soup'
  ].forEach(id => event.remove({ id: id }))
})
