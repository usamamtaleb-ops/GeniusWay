'use strict';
const { contextBridge, ipcRenderer } = require('electron');
const call = (name) => (...args) => ipcRenderer.invoke(name, ...args);
const on = (name) => (fn) => ipcRenderer.on(name, (_, ...args) => fn(...args));
contextBridge.exposeInMainWorld('rufuf', {
  start: call('start'), list: call('list'), walk: call('walk'), dupes: call('dupes'), cancel: call('cancel'),
  trash: call('trash'), trashDupes: call('trash-dupes'), open: call('open'), reveal: call('reveal'),
  pickFolder: call('pick-folder'), setHome: call('set-home'), setIcons: call('set-icons'),
  usage: call('usage'), usageDir: call('usage-dir'), usageRemoved: call('usage-removed'),
  search: call('search'), text: call('text'), read: call('read'), toJpg: call('to-jpg'),
  tidyPlan: call('tidy-plan'), tidy: call('tidy'), tidyUndo: call('tidy-undo'), tidyAuto: call('tidy-auto'),
  onHit: on('hit'), onTidied: on('tidied'),
  onBatch: on('batch'), onProgress: on('progress'), onOpenTarget: on('open-target'),
});
