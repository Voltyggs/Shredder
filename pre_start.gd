extends Control

const bg := Color(.159, .385, .307)
const panel := Color(.11, .2, .16)
const row := Color(.2, .3, .26)
const row_selected := Color(.32, .52, .42)
const button := Color(.173, .3, .423)
const button_hover := Color(.23, .38, .53)
const button_off := Color(.22, .26, .25)
const text := Color(.95, .97, .95)
const test_off := Color(.5, .56, .53)
const preview_seconds := 15.0

var entries := []
var row_nodes := []
var selected := -1 
var prevew_id := 0

var list_box : VBoxContainer
var preview_layer : AudioStreamPlayer
var cover_rect : TextureRect
var title_label : Label
var meta_label : Label
var stats_label : Label
var play_button : Button
var edit_button : Button
var copy_button : Button
var delete_button : Button
