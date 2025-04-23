if LOCALE_deDE then
	if not ICON_SELECTION_CLICK then ICON_SELECTION_CLICK = "Klicken, um in der Liste zu sehen" end
	if not ICON_SELECTION_DRAG then ICON_SELECTION_DRAG = "Symbol hierher ziehen, um es als Euer Anzeigebild zu verwenden" end
	if not ICON_SELECTION_NOTINLIST then ICON_SELECTION_NOTINLIST = "Dieses Symbol ist nicht in der Liste" end
	if not ICON_SELECTION_TITLE_CURRENT then ICON_SELECTION_TITLE_CURRENT = "Aktuell ausgewählt" end
	if not ICON_SELECTION_TITLE_CUSTOM then ICON_SELECTION_TITLE_CUSTOM = "Benutzerdefiniertes Symbol" end
	if not MACRO_POPUP_CHOOSE_ICON then MACRO_POPUP_CHOOSE_ICON = "Ein Symbol wählen:" end
elseif LOCALE_zhCN then
	if not ICON_SELECTION_CLICK then ICON_SELECTION_CLICK = "点击在列表中浏览" end
	if not ICON_SELECTION_DRAG then ICON_SELECTION_DRAG = "将一个图标拖曳至此处来显示" end
	if not ICON_SELECTION_NOTINLIST then ICON_SELECTION_NOTINLIST = "此图标不在列表中" end
	if not ICON_SELECTION_TITLE_CURRENT then ICON_SELECTION_TITLE_CURRENT = "当前已选择" end
	if not ICON_SELECTION_TITLE_CUSTOM then ICON_SELECTION_TITLE_CUSTOM = "自定图标" end
	if not MACRO_POPUP_CHOOSE_ICON then MACRO_POPUP_CHOOSE_ICON = "选择一个图标：" end
elseif LOCALE_zhTW then
	if not ICON_SELECTION_CLICK then ICON_SELECTION_CLICK = "點擊以在列表中查看" end
	if not ICON_SELECTION_DRAG then ICON_SELECTION_DRAG = "拖曳一個圖示至此處以做為你的顯示" end
	if not ICON_SELECTION_NOTINLIST then ICON_SELECTION_NOTINLIST = "此圖示不在列表裡" end
	if not ICON_SELECTION_TITLE_CURRENT then ICON_SELECTION_TITLE_CURRENT = "目前選擇" end
	if not ICON_SELECTION_TITLE_CUSTOM then ICON_SELECTION_TITLE_CUSTOM = "自訂圖示" end
	if not MACRO_POPUP_CHOOSE_ICON then MACRO_POPUP_CHOOSE_ICON = "選擇一個圖示：" end
else
	if not ICON_SELECTION_CLICK then ICON_SELECTION_CLICK = "Click to view in the list" end
	if not ICON_SELECTION_DRAG then ICON_SELECTION_DRAG = "Drag an icon here to use it as your display" end
	if not ICON_SELECTION_NOTINLIST then ICON_SELECTION_NOTINLIST = "This icon is not in the list" end
	if not ICON_SELECTION_TITLE_CURRENT then ICON_SELECTION_TITLE_CURRENT = "Currently Selected" end
	if not ICON_SELECTION_TITLE_CUSTOM then ICON_SELECTION_TITLE_CUSTOM = "Custom Icon" end
	if not MACRO_POPUP_CHOOSE_ICON then MACRO_POPUP_CHOOSE_ICON = "Choose an Icon:" end
end