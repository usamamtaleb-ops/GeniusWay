'use strict';
const fs = require('fs/promises');
const path = require('path');

const exists = (p) => fs.lstat(p).then(() => true, () => false);

/** `name.jpg`, or `name (2).jpg` when that is taken. */
async function freeName(p) {
  const { dir, name, ext } = path.parse(p);
  for (let n = 1; ; n++) {
    const q = n === 1 ? p : path.join(dir, `${name} (${n})${ext}`);
    if (!await exists(q)) return q;
  }
}
module.exports = { freeName, exists };
