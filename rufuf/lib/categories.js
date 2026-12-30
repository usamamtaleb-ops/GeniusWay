'use strict';
// Which shelf each file extension belongs on. Order is the order of the shelves.
const CATEGORIES = [
  { id: 'image', ext: 'jpg jpeg jfif png gif bmp webp avif tif tiff svg ico heic heif hif raw cr2 cr3 nef arw dng psd' },
  { id: 'word', ext: 'doc docx docm dot dotx rtf odt txt md' },
  { id: 'pdf', ext: 'pdf' },
  { id: 'excel', ext: 'xls xlsx xlsm xlsb csv ods' },
  { id: 'slides', ext: 'ppt pptx pptm pps ppsx odp' },
  { id: 'video', ext: 'mp4 mkv mov avi wmv webm m4v 3gp mpg mpeg flv' },
  { id: 'audio', ext: 'mp3 wav m4a aac ogg oga opus flac wma amr' },
  { id: 'archive', ext: 'zip rar 7z tar gz iso' },
];
const byExt = new Map();
for (const c of CATEGORIES) for (const e of c.ext.split(' ')) byExt.set(e, c.id);

const extOf = (name) => {
  const i = name.lastIndexOf('.');
  return i > 0 ? name.slice(i + 1).toLowerCase() : '';
};
const categoryOf = (name) => byExt.get(extOf(name)) || 'other';
const isHeic = (name) => /\.(heic|heif|hif)$/i.test(name);
// Formats Chromium can draw by itself.
const isWebImage = (name) => /\.(jpe?g|jfif|png|gif|bmp|webp|avif|svg|ico)$/i.test(name);

module.exports = { categoryOf, extOf, isHeic, isWebImage };
