// priority: 100

ServerEvents.recipes(event => {
  [
    'everycomp:fd/betterarcheology/cutting/rotten_log',
    'everycomp:fd/luphieclutteredmod/cutting/luphie_flowering_pink_log',
    'everycomp:fd/luphieclutteredmod/cutting/luphie_flowering_yellow_log',
    'everycomp:fd/luphieclutteredmod/cutting/luphie_flowering_yellow_wood'
  ].forEach(id => event.remove({ id: id }))
})
