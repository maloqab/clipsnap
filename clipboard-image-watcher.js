#!/usr/bin/osascript -l JavaScript
//
// clipsnap — clipboard-image-watcher.js
//
// Polls the macOS clipboard once per second. Whenever a NEW image is copied,
// it is saved as a timestamped PNG into the destination folder. Non-image
// copies (text, files) are ignored.
//
// Destination: $CLIP_SAVE_DIR if set, otherwise ~/Desktop/Clips.
// Runs as a LaunchAgent (see install.sh).
//
ObjC.import('AppKit');
ObjC.import('Foundation');

(function () {
  'use strict';

  var home = ObjC.unwrap($.NSHomeDirectory());

  function destinationDirectory() {
    var env = $.NSProcessInfo.processInfo.environment;
    var custom = env.objectForKey('CLIP_SAVE_DIR');
    if (custom && !custom.isNil()) {
      var value = ObjC.unwrap(custom);
      if (value && value.length > 0) {
        return value;
      }
    }
    return home + '/Desktop/Clips';
  }

  var dest = destinationDirectory();
  $.NSFileManager.defaultManager
    .createDirectoryAtPathWithIntermediateDirectoriesAttributesError(dest, true, $(), null);

  var pb = $.NSPasteboard.generalPasteboard;
  var last = pb.changeCount; // ignore whatever is already on the clipboard at launch

  function timestamp() {
    var fmt = $.NSDateFormatter.alloc.init;
    fmt.dateFormat = 'yyyy-MM-dd_HH-mm-ss-SSS';
    return ObjC.unwrap(fmt.stringFromDate($.NSDate.date));
  }

  function saveImage() {
    // Prefer PNG bytes if present; otherwise convert TIFF -> PNG.
    var data = pb.dataForType('public.png');
    var isPng = data && !data.isNil();
    if (!isPng) {
      data = pb.dataForType('public.tiff');
    }
    if (!data || data.isNil()) {
      return; // not an image copy
    }

    var out = data;
    if (!isPng) {
      var rep = $.NSBitmapImageRep.imageRepWithData(data);
      if (!rep || rep.isNil()) { return; }
      out = rep.representationUsingTypeProperties(4, $.NSDictionary.dictionary); // 4 = .png
      if (!out || out.isNil()) { return; }
    }

    var path = dest + '/clip-' + timestamp() + '.png';
    out.writeToFileAtomically(path, true);
  }

  while (true) {
    var cc = pb.changeCount;
    if (cc !== last) {
      last = cc;
      try { saveImage(); } catch (e) {}
    }
    $.NSThread.sleepForTimeInterval(1.0);
  }
})();
