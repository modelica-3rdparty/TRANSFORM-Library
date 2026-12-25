within TRANSFORM.Utilities.Visualizers;
model IconColorMap_1D "Colors of an array of variables for use in an icon"
  parameter Integer n = 1 "# of colored items (e.g., n = pipe.geometry.nV)";
  parameter Boolean showColors = false "Toggle dynamic color display"  annotation(Dialog(tab="Visualization",group="Color Coding"));
  input Real val[n] "Variables shown as colors" annotation(Dialog(tab="Visualization",group="Color Coding",enable=showColors));
  input Real val_min "val <= val_min is mapped to colorMap[1,:]" annotation(Dialog(tab="Visualization",group="Color Coding",enable=showColors));
  input Real val_max "val >= val_max is mapped to colorMap[end,:]" annotation(Dialog(tab="Visualization",group="Color Coding",enable=showColors));
  parameter Integer n_colors=64 "# of colors in the color map, best a multiple of 4" annotation(Dialog(tab="Visualization",group="Color Coding",enable=showColors));
  replaceable function colorMap =
      Modelica.Mechanics.MultiBody.Visualizers.Colors.ColorMaps.jet
          constrainedby Modelica.Mechanics.MultiBody.Interfaces.partialColorMap
      "Function defining the color map"
            annotation(choicesAllMatching=true, Dialog(enable=showColors,tab="Visualization",group="Color Coding"));
  Real dynColor[n,3] "Color of each val as red, green and blue";
protected
  final parameter Real colorMapData_[n_colors,3]=colorMap(n_colors)
    "Color map table; a named parameter so that OpenModelica can generate code for it (#109)";
equation
   for i in 1:n loop
     // Event-free: Modelica.Mechanics.MultiBody.Visualizers.Colors.scalarToColor makes a state event at
     // every color change in a tool that inlines it, also with showColors = false.
     dynColor[i,:] = TRANSFORM.Utilities.Visualizers.Functions.scalarToColor(val[i], val_min, val_max, colorMapData_);
   end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>To be extended by a model whose icon shows an array of variables as colors, such as the temperatures along a pipe: bind <code>val</code> and its range, and use <code>dynColor[i,:]</code> in the graphics of the icon where <code>showColors</code> is true. On its own it changes no color. <a href=\"modelica://TRANSFORM.Utilities.Visualizers.IconColorMap\">IconColorMap</a> does this for one variable.</p>
</html>"));
end IconColorMap_1D;
