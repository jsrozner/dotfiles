// Taken from https://stackoverflow.com/questions/273789/is-there-a-version-of-javascripts-string-indexof-that-allows-for-regular-expr

function regexIndexOf(string, regex, startpos) {
    var indexOf = string.substring(startpos || 0).search(regex);
    return (indexOf >= 0) ? (indexOf + (startpos || 0)) : indexOf;
}

function regexLastIndexOf(string, regex, startpos) {
    regex = (regex.global) ? regex : new RegExp(regex.source, "g" + (regex.ignoreCase ? "i" : "") + (regex.multiLine ? "m" : ""));
    if(typeof (startpos) == "undefined") {
        startpos = string.length;
    } else if(startpos < 0) {
        startpos = 0;
    }
    var stringToWorkWith = string.substring(0, startpos + 1);
    var lastIndexOf = -1;
    var nextStop = 0;
    while((result = regex.exec(stringToWorkWith)) != null) {
        lastIndexOf = result.index;
        regex.lastIndex = ++nextStop;
    }
    return lastIndexOf;
}

function jumpHeading(isForward) {
  console.log("in jump heading");
	const editor = view.editor;
  // returns Editor position - {line, ch}
	let posToSearchFrom = editor.getCursor();
	posToSearchFrom.line += isForward ? 1 : -1;
  // reeturns a number that is the offset of line +- 1
	const cursorOffset = editor.posToOffset(posToSearchFrom);
	const lookupToUse = isForward ? regexIndexOf : regexLastIndexOf;
	let headingOffset = lookupToUse(editor.getValue(), /^#(#*) /gm, cursorOffset);
	// If not found from the cursor position, try again from the document beginning (or reverse beginning)
	if (headingOffset === -1)
		headingOffset = lookupToUse(editor.getValue(), /^#(#*) /gm);
	const newPos = editor.offsetToPos(headingOffset);
	editor.setCursor(newPos);
}

// function simArrowUp() {
//   console.log('sim arrow up keydown');
//   const simulateArrowUp = (eventType) => {
//     console.log(`sim arrowup ${eventType}`);
//     const event = new KeyboardEvent(eventType, {
//       key: 'ArrowUp',
//       code: 'ArrowUp',
//       // keyCode: 38,
//       // which: 38,
//       shiftKey: false,
//       ctrlKey: false,
//       altKey: false,
//       metaKey: false,
//       bubbles: true,
//     });
//     document.dispatchEvent(event);
//   }
//   console.log('calling on window');
//   simulateArrowUp('keydown');
//   simulateArrowUp('keypress');
//   simulateArrowUp('keyup');
//
// };

// josh
// might not play well with actual keyboard interaction / highlight - should probably await? not sure
function moveUpSkipCollapsed(isUp) {
  const editor = view.editor;
    if (isUp) {
      editor.exec('goUp')
    } else {
      editor.exec('goDown')
    }
}

