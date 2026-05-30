extends Control

@onready var buttons = $Button
@onready var texts = $Text
@onready var errors = $Error
@onready var bases = $Base64

@onready var errorsfx = $ErrorSFX
@onready var clicksfx = $ButtonSFX
@onready var upsfx = $UpSFX
@onready var cancelsfx = $CancelSFX
@onready var checksfx = $CheckboxSFX
@onready var unchecksfx = $Checkbox2SFX
@onready var savesfx = $SaveSFX

@onready var opendialog = $OpenDialog
@onready var savedialog = $SaveDialog

@onready var errortimer = $ErrorTimer

var errorlist = PackedStringArray([
	"Okay",
	"Generic failure",
	"Unavailable",
	"Unconfigured",
	"Unauthorized",
	"Parameter range",
	"Out of memory",
	"File not found",
	"Bad drive",
	"Bad path",
	"No permission",
	"File already in use",
	"Can't open file",
	"Can't write to file",
	"Can't read file",
	"File is unrecognized",
	"File is corrupt",
	"Missing dependencies",
	"End of file",
	"Can't open",
	"Can't create",
	"Query failed",
	"Already in use",
	"Locked",
	"Timeout",
	"Can't connect",
	"Can't resolve",
	"Connection error",
	"Can't acquire resource",
	"Can't fork",
	"Invalid data error",
	"Invalid parameter error",
	"Already exists",
	"Does not exist",
	"Can't read database",
	"Can't write to database",
	"Compilation failed",
	"Method not found",
	"Linking failed",
	"Script failed",
	"Cyclic link failure",
	"Invalid declaration",
	"Duplicate symbol",
	"Parse error",
	"Busy",
	"Skipped",
	"Help me oh god",
	"Bugs in my skin",
	"Printer ignited",
	"Wrong first 4 bytes" # 49
])

var data
var filename
var newdata

# Script functions
func show_error_message(num):
	texts.visible = false
	errors.text = errorlist[num]
	errors.visible = true
	errortimer.start()
	errorsfx.play()

func hide_error_message():
	errortimer.stop()
	texts.visible = true
	errors.visible = false

func set_lockup(foo):
	buttons.disabled = foo
	bases.disabled = foo

# Signal functions
func _on_button_pressed():
	set_lockup(true)
	clicksfx.play()
	opendialog.show()

func _on_open_file(path : String):
	var s = path.split("/", false)
	filename = s[s.size() - 1]
	var parentdirectory = path.substr(0, path.rfind("/") + 1)
	opendialog.root_subfolder = parentdirectory
	savedialog.root_subfolder = parentdirectory
	print("Opening " + path)
	data = FileAccess.get_file_as_bytes(path)
	var check = FileAccess.get_open_error()
	if check:
		show_error_message(check)
		set_lockup(false)
	else:
		if data.get(0) == 0x4D and data.get(1) == 0x54 and data.get(2) == 0x68 and data.get(3) == 0x64: # Check for MThd file signature
			upsfx.play()
			newdata = ( # Todo: is this XML data ripe for the picking?
				'<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">\n' \
				+ '	<Meta name="ExplicitAutoJoints">true</Meta>\n' \
				+ '	<External>null</External>\n' \
				+ '	<External>nil</External>\n' \
				+ '	<Item class="StringValue" referent="">\n' \
				+ '		<Properties>\n' \
				+ '			<string name="Value">%s</string>\n' \
				+ '			<BinaryString name="AttributesSerialize"></BinaryString>\n' \
				+ '			<SecurityCapabilities name="Capabilities">0</SecurityCapabilities>\n' \
				+ '			<bool name="DefinesCapabilities">false</bool>\n' \
				+ '			<string name="Name">%s</string>\n' \
				+ '			<int64 name="SourceAssetId">-1</int64>\n' \
				+ '			<BinaryString name="Tags"></BinaryString>\n' \
				+ '		</Properties>\n' \
				+ '	</Item>\n' \
				+ '</roblox>\n' \
			)
			if bases.button_pressed:
				newdata = newdata % [Marshalls.raw_to_base64(data), filename]
			else:
				newdata = newdata % [data.hex_encode(), filename]
			savedialog.show()
		else:
			show_error_message(49)
			set_lockup(false)

func _on_save_file(path):
	var parentdirectory = path.substr(0, path.rfind("/") + 1)
	opendialog.root_subfolder = parentdirectory
	savedialog.root_subfolder = parentdirectory
	if not path.ends_with(".rbxmx"):
		path += ".rbxmx"
	print("Preparing to write " + path)
	var newfile = FileAccess.open(path, FileAccess.WRITE)
	var check = FileAccess.get_open_error()
	if check:
		show_error_message(check)
		set_lockup(false)
	else:
		newfile.store_string(newdata)
		set_lockup(false)
		savesfx.play()
		print("Wrote to " + path)

func _on_cancel():
	set_lockup(false)
	cancelsfx.play()

func _on_box_toggled(toggled):
	if toggled:
		checksfx.play()
	else:
		unchecksfx.play()
