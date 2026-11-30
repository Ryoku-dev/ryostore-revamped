"""Static extractors behind `derive`: each reads upstream source, never runs it."""
from . import components, ii_widgets, inir_widgets, macshell_widgets, palettes, presets, serpantinum

EXTRACTORS = {
    "ii-widgets-registry": ii_widgets,
    "serpantinum-widget-registry": serpantinum,
    "inir-widgets-list": inir_widgets,
    "macshell-widgets": macshell_widgets,
    "json-palettes": palettes,
    "json-presets": presets,
    "component-folders": components,
}
