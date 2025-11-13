extends Node

var window_data: Dictionary[GE.WindowID, WindowData]
var packed_windows: Dictionary[GE.WindowID, PackedScene]
var window_ids_by_category: Dictionary[GE.WindowCategory, Array]


var _alt_internal_names: Dictionary[GE.WindowID, String] = {
	
}

var _alt_internal_category_names: Dictionary[GE.WindowCategory, String] = {

}

func _get_internal_window_name(window_id: GE.WindowID) -> String:
	if window_id in _alt_internal_names:
		return _alt_internal_names[window_id]
	else:
		return GE.WindowID.find_key(window_id).to_lower()

func _get_internal_category_name(category: GE.WindowCategory) -> String:
	if category in _alt_internal_category_names:
		return _alt_internal_category_names[category]
	else:
		return GE.WindowCategory.find_key(category).to_lower()

func _ready():

	var window_data_dir := "res://custom_resources/windows/"
	var packed_windows_dir := "res://scenes/windows/"

	for resource_path in get_resource_paths_recursive(window_data_dir):
		var resource = ResourceLoader.load(resource_path)
		if resource is not WindowData: continue
		var this_window_data := resource as WindowData
		window_data[this_window_data.id] = this_window_data
		window_ids_by_category.get(this_window_data.category, []).append(this_window_data.id)

	for window_id in window_data:
		var category := window_data[window_id].category
		packed_windows[window_id] = ResourceLoader.load(
			packed_windows_dir + _get_internal_category_name(category) + '/' + _get_internal_window_name(window_id) + ".tscn"
		)


func get_resource_paths_recursive(directory_path: String) -> Array[String]:
	var resource_paths: Array[String]
	for path in ResourceLoader.list_directory(directory_path):
		if path.ends_with('/'): resource_paths.append_array(get_resource_paths_recursive(directory_path.path_join(path)))
		else: resource_paths.append(directory_path.path_join(path))
	return resource_paths


func get_purchasable_windows(rank: int) -> Array[WindowData]:
	var purchasable_windows: Array[WindowData]
	for window: WindowData in window_data.values():
		if window.required_rank <= rank: purchasable_windows.append(window)
	return purchasable_windows