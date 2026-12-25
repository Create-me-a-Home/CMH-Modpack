// priority: 0

// 1.2.0-beta.4: QuestLog is replaced by Ember's Questing. Once per player, the progress QuestLog
// saved in <world>/playerdata/<uuid>.questlog.dat is carried over. The converted quests keep their
// QuestLog id without the "questlog:" namespace, and their tasks keep the order of the objectives.
// The QuestLog file is never modified. Quests set aside for now (.json.disabled) are unknown to
// Ember's Questing: the import runs again at each login until none is left, so they come back with it.

var CMH_QUESTLOG_IMPORT_TAG = 'cmh_questlog_imported'
var CMH_NBT_COMPOUND = 10

var cmhQuestlogFile = (server, player) => {
  var LevelResource = Java.loadClass('net.minecraft.world.level.storage.LevelResource')
  var dir = server.getWorldPath(LevelResource.PLAYER_DATA_DIR)
  // Not dir.resolve(name): Rhino finds it ambiguous, as KubeJS can also turn a string into a Path.
  return dir.getFileSystem().getPath(String(dir), `${player.stringUuid}.questlog.dat`)
}

var cmhImportQuestlog = (server, player) => {
  var root = NBTIO.read(cmhQuestlogFile(server, player))
  var result = { completed: 0, progressed: 0, unknown: 0 }
  if (!root) return result
  root.getAllKeys().forEach(key => {
    key = String(key)
    if (!key.startsWith('questlog:') || root.getTagType(key) != CMH_NBT_COMPOUND) return
    var quest = key.substring('questlog:'.length)
    var saved = root.getCompound(key)
    if (String(EmbersQuesting.state(player, quest)) == 'unknown') {
      result.unknown++
      return
    }
    if (EmbersQuesting.isCompleted(player, quest)) return
    if (saved.getBoolean('completed')) {
      if (EmbersQuesting.completeQuiet(player, quest)) result.completed++
      return
    }
    var objectives = saved.getList('objectives', CMH_NBT_COMPOUND)
    var tasks = EmbersQuesting.taskProgress(player, quest)
    var moved = false
    for (var i = 0; i < objectives.size() && i < tasks.length; i++) {
      var units = objectives.getCompound(i).getInt('units')
      // TaskProgress may expose value as a field or as a record accessor, value().
      var current = typeof tasks[i].value == 'function' ? tasks[i].value() : tasks[i].value
      if (units > Number(current)) {
        EmbersQuesting.setTaskProgress(player, quest, i, units)
        moved = true
      }
    }
    if (moved) result.progressed++
  })
  return result
}

PlayerEvents.loggedIn(event => {
  var player = event.player
  if (!player || player.fake) return
  if (!Platform.isLoaded('embersquesting') || Platform.isLoaded('questlog')) return
  if (player.persistentData.getBoolean(CMH_QUESTLOG_IMPORT_TAG)) return
  try {
    var result = cmhImportQuestlog(event.server, player)
    // A rerun only raises progress, but it also completes again a quest an operator reset in between.
    if (result.unknown == 0) player.persistentData.putBoolean(CMH_QUESTLOG_IMPORT_TAG, true)
    console.info(`QuestLog progress of ${player.username}: ${result.completed} completed, ${result.progressed} in progress, ${result.unknown} unknown`)
    if (result.completed + result.progressed > 0) {
      player.tell(Text.translate('cmh.questlog_import.done', String(result.completed), String(result.progressed)))
    }
  } catch (error) {
    // Not marked as imported: the next login tries again.
    console.error(`QuestLog progress of ${player.username} could not be imported: ${error}`)
  }
})
