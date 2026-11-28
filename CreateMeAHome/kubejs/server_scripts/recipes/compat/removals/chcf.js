// priority: 100

ServerEvents.recipes(event => {
  [
    'chcf:chipped_big_lantern/big_lantern',
    'chcf:chipped_big_lantern/donut_lantern',
    'chcf:chipped_big_lantern/tall_lantern',
    'chcf:chipped_big_lantern/wide_lantern',
    'chcf:chipped_big_soul_lantern/big_soul_lantern',
    'chcf:chipped_big_soul_lantern/donut_soul_lantern',
    'chcf:chipped_big_soul_lantern/tall_soul_lantern',
    'chcf:chipped_big_soul_lantern/wide_soul_lantern'
  ].forEach(id => event.remove({ id: id }))
})
