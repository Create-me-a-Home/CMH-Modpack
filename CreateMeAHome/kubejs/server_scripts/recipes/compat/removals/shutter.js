// priority: 100

ServerEvents.recipes(event => {
  [
    'shutter:cypress_shutter',
    'shutter:gingerbread_shutter',
    'shutter:muddy_oak_shutter'
  ].forEach(id => event.remove({ id: id }))
})
