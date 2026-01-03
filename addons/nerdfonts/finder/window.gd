@tool
extends AcceptDialog


const CATEGORIES: Array[String] = ["cod", "custom", "dev", "extra", "fa", "fae", "iec", "indent", "indentation", "linux", "md", "oct", "pl", "ple", "pom", "seti", "weather"]

const cheatsheet: Dictionary = preload("../All.gd").all

var selected_category: String = "md"
var first_popup: bool = true


func _ready() -> void:
	# Populate category dropdown
	var category_btn := $Box/Filters/Category as OptionButton
	for i in range(CATEGORIES.size()):
		category_btn.add_item(CATEGORIES[i], i)
	# Default to "md" (Material Design - largest set)
	category_btn.select(CATEGORIES.find("md"))
	category_btn.item_selected.connect(_on_category_selected)


func _on_category_selected(index: int) -> void:
	selected_category = CATEGORIES[index]
	query_options($Box/Filters/Search.text)


func _on_search_text_changed(new_text: String) -> void:
	query_options(new_text)


func fetch_options() -> void:
	var template := $Box/Option as Button
	var options := $Box/Scroll/Options as HFlowContainer
	for type in cheatsheet.keys():
		for icon in cheatsheet[type].keys():
			var option := template.duplicate() as Button
			option.set_meta(&"text", icon)
			option.set_meta(&"type", type)
			options.add_child(option)
			var glyph: String = cheatsheet[type][icon]
			option.tooltip_text = type + "-" + icon + "\nUnicode: " + String.num_uint64(glyph.unicode_at(0), 16, false)
			var option_icon := option.get_node(^"Margin/Box/Icon") as Label
			var option_name := option.get_node(^"Margin/Box/Name") as Label
			option_icon.icon_type = type
			option_icon.icon_name = icon
			option_name.text = icon
			option.name = (type + "_" + icon).to_pascal_case().validate_node_name()
			option.visible = false

	query_options()

	$Fetching.visible = false


func query_options(search_term: String = "") -> void:
	var options := $Box/Scroll/Options as HFlowContainer
	var results: int = 0
	for option in options.get_children():
		var type: String = option.get_meta(&"type", "")
		var text: String = option.get_meta(&"text", "")
		if type == selected_category and (text.find(search_term.to_lower()) > -1 or search_term.is_empty()):
			option.visible = true
			results += 1
		else:
			option.visible = false

	$Box/Scroll.visible = results > 0
	$Box/NoResults.visible = results == 0


func show_window() -> void:
	if first_popup:
		popup_centered()
		first_popup = false
		var search := $Box/Filters/Search as LineEdit
		search.placeholder_text = "Filter by name..."
		if has_theme_icon(&"Search", &"EditorIcons"):
			search.right_icon = get_theme_icon(&"Search", &"EditorIcons")
		await get_tree().create_timer(0.25).timeout
		fetch_options()
	else:
		popup()
