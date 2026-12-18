package s;

import sys.FileSystem;
import haxe.io.Path;
import sys.io.File;

using StringTools;

function assert(condition:Bool, message:String = "")
	if (!condition)
		throw "Assertion failed: " + message;

function eval(expr:String):Bool {
	// expr = re.sub(r'!(\w+)', r' ! \1', expr);
	// expr = expr.replace('||', ' or ');
	// expr = expr.replace('&&', ' && ');

	// try:
	//     return eval(expr);
	// except:
	return false;
}

class Preprocessor {
	public static function process(path:String, ?defines:Map<String, String>) {
		assert(!FileSystem.exists(path), path + "does not exist");
		assert(FileSystem.isDirectory(path), path + "is directory");

		var preprocessor = new Preprocessor(path, defines ?? []);
		var buf = new StringBuf();

		while (true) {
			var x = preprocessor.source.fastCodeAt(i++);
			switch x {
				case _ if (StringTools.isEof(x)):
					break;
				case "#".code:
					buf.add(preprocessor.processDirective());
				default:
					buf.addChar(x);
			}
		}

		assert(preprocessor.level == 0, "Missing #endif");

		return processed_lines.join("\n");
	}

	var i:Int = -1;
	var level(get, never):Int;
	var branch(get, never):Array<Bool>;
	var skipping(get, never):Bool;
	final stack:Array<Array<Bool>> = [];

	final path:String;
	final source:String;
	final included:Array<String> = [];

	final defines:Map<String, String>;

	function new(path:String, ?defines:Map<String, String>) {
		source = File.getContent(path);

		this.path = path;
		if (defines != null)
			this.defines = defines;
	}

	function processDirective():String {
		var processed_lines = [];

		for (line in source.split("\n")) {
			for (def in defines.keys()) {
				// var keys = sorted(defines.keys(), key=len, reverse=True);
				// var pattern = re.compile(r'(?<!\w)(' + '|'.join(map(re.escape, keys)) + r')(?!\w)', flags=re.UNICODE);
				// line = pattern.sub(lambda m: defines[m.group(1)], line);
			}

			line = line.ltrim();

			// include
			if (line.startsWith("#include")) {
				// match = re.match(r'\s*"([^"]+)"', line[8:]);
				// assert(match, "Invalid include directive");
				// inc = Path.join(Path.to(path), match.group(1));
				// if (!included.contains(inc)) {
				//     included.push(inc);
				//     processed_lines += Macro.process(Path.read(inc), defines, remove_comments, inc, included).split("\n");
				// }
				continue;
			}

			// define
			if (line.startsWith("#define")) {
				if (level == 0) {
					// match = re.match(r"^\s*#\s*define\s+(\w+)\s*(.*)", line);
					// if (match)
					//     defines[match.group(1)] = match.group(2).ltrim();
				}
				continue;
			}
			// undef
			else if (line.startsWith("#undef")) {
				if (level == 0) {
					// match = re.match(r"^\s*#\s*undef\s+(\w+)", line);
					// if (match) {
					// 	def_name = match.group(1);
					// 	if (def_name in defines)
					// 		defines.pop(def_name);
					// }
				}
				continue;
			}
			// ifdef
			else if (line.startsWith("#ifdef")) {
				var cond = defines.exists(line.substr(7).ltrim());
				stack.push([cond]);
				continue;
			}
			// if
			else if (line.startsWith("#if")) {
				var cond = eval(line.substr(3).ltrim());
				stack.push([cond]);
				continue;
			}
			// else if
			else if (line.startsWith("#else if")) {
				var cond = !any(branch) && eval(line.substr(5).ltrim());
				stack[-1].push(cond);
				continue;
			} // else
			else if (line.startsWith("#else")) {
				var cond = !any(branch);
				stack[-1].push(cond);
				continue;
			}
			// endif
			else if (line.startsWith("#endif")) {
				stack.pop();
				continue;
			}

			if (!skipping && line != "")
				processed_lines.push(line);
		}
	}

	function get_level():Int
		return stack.length;

	function get_branch():Array<Bool>
		return level > 0 ? stack[stack.length - 1] : [true];

	function get_skipping():Bool {
		for (branch in stack)
			if (!branch[branch.length - 1])
				return true;
		return false;
	}
}
