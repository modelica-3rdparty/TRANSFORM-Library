within TRANSFORM.Utilities.Visualizers.Functions;
function scalarToColor "Map a scalar to a color of a color map, without events"
  extends Modelica.Icons.Function;
  input Real T "Scalar value";
  input Real T_min "T <= T_min is mapped to colorMap[1,:]";
  input Real T_max "T >= T_max is mapped to colorMap[end,:]";
  input Real colorMap[:,3] "Color map";
  output Real color[3] "Color of scalar value T";
algorithm
  color := colorMap[1 + noEvent(integer((size(colorMap, 1) - 1)*(max(T_min, min(T, T_max)) - T_min)/(T_max - T_min))), :];
  annotation (Inline=true, Documentation(info="<html>
<p>
Returns the rgb color <code>Real[3]</code> of the value <code>T</code>: the row of <code>colorMap</code> whose band holds
<code>T</code>, with <code>T_min</code> mapped to <code>colorMap[1,:]</code> and <code>T_max</code> to
<code>colorMap[end,:]</code>. Values outside the range take the color of the nearest end.
</p>
<p>
The row is</p>
<blockquote><pre>
i = 1 + integer((size(colorMap,1) - 1)*(max(T_min, min(T, T_max)) - T_min)/(T_max - T_min))
</pre></blockquote>
<p>
the same as
<a href=\"modelica://Modelica.Mechanics.MultiBody.Visualizers.Colors.scalarToColor\">Modelica.Mechanics.MultiBody.Visualizers.Colors.scalarToColor</a>,
but with <code>integer()</code> inside <code>noEvent()</code>. The color is meant for icons and animation only and no
equation reads it, so a change of color needs no event. Without <code>noEvent()</code> a tool that inlines the function
can make a state event at every change of color, also where the colors are not shown, and that slows the simulation
and changes its solver steps.
</p>
<p>
Use it only for display: a value that feeds back into the model must not jump without an event.
</p>
<h4>See also</h4>
<p>
<a href=\"modelica://TRANSFORM.Utilities.Visualizers.IconColorMap\">IconColorMap</a>,
<a href=\"modelica://TRANSFORM.Utilities.Visualizers.IconColorMap_1D\">IconColorMap_1D</a>,
<a href=\"modelica://Modelica.Mechanics.MultiBody.Visualizers.Colors.ColorMaps\">Modelica.Mechanics.MultiBody.Visualizers.Colors.ColorMaps</a>.
</p>
</html>"));
end scalarToColor;
