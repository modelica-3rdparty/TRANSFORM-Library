within TRANSFORM.Utilities.Visualizers;
model IconColorMap "Color of a variable for use in an icon"
  parameter Boolean showColors = false "Toggle dynamic color display"  annotation(Dialog(tab="Visualization",group="Color Coding"));
  input Real val "Variable shown as a color" annotation(Dialog(tab="Visualization",group="Color Coding",enable=showColors));
  input Real val_min "val <= val_min is mapped to colorMap[1,:]" annotation(Dialog(tab="Visualization",group="Color Coding",enable=showColors));
  input Real val_max "val >= val_max is mapped to colorMap[end,:]" annotation(Dialog(tab="Visualization",group="Color Coding",enable=showColors));
  parameter Integer n_colors=64 "# of colors in the color map, best a multiple of 4" annotation(Dialog(tab="Visualization",group="Color Coding",enable=showColors));
  replaceable function colorMap =
      Modelica.Mechanics.MultiBody.Visualizers.Colors.ColorMaps.jet
          constrainedby Modelica.Mechanics.MultiBody.Interfaces.partialColorMap
      "Function defining the color map"
            annotation(choicesAllMatching=true, Dialog(enable=showColors,tab="Visualization",group="Color Coding"));
  // Event-free: Modelica.Mechanics.MultiBody.Visualizers.Colors.scalarToColor makes a state event at
  // every color change in a tool that inlines it, also with showColors = false.
  Real dynColor[3] = TRANSFORM.Utilities.Visualizers.Functions.scalarToColor(val, val_min, val_max, colorMapData_) "Color of val as red, green and blue";
protected
  final parameter Real colorMapData_[n_colors,3]=colorMap(n_colors)
    "Color map table; a named parameter so that OpenModelica can generate code for it (#109)";
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>To be extended by a model whose icon shows a variable as a color: bind <code>val</code> and its range, and use <code>dynColor</code> in the graphics of the icon where <code>showColors</code> is true. On its own it changes no color. <a href=\"modelica://TRANSFORM.Utilities.Visualizers.IconColorMap_1D\">IconColorMap_1D</a> does this for an array.</p>
</html>"));
end IconColorMap;
