within TRANSFORM.Utilities.Visualizers.BaseClasses;
partial model Scaling "Base for a display of one number on a scale"
  parameter Real min=0 "Value at the low end of the scale";
  parameter Real max=1 "Value at the high end of the scale";
  Real scaled "Number to show, in the user's scale";
  Real unScaled "Place on the scale: 0 at min, 1 at max, not limited";
protected
  // Decided from parameters only: a display must neither stop a run nor make an event
  final parameter Real perUnit=if abs(max - min) > 0 then 1/(max - min) else 0
    "Change of the place per unit of the number, zero for a scale without length";
equation
  unScaled = (scaled - min)*perUnit;
  annotation (Documentation(info="<html>
<p>Base for a display of one number. It computes the place of the number on a linear scale. A model that extends it gives one equation for <code>scaled</code> and draws <code>unScaled</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>A number outside the scale gives a place below 0 or above 1. The drawing has to limit it where needed.</li>
<li><code>min</code> may be larger than <code>max</code>; the scale is then reversed.</li>
<li>If both ends are equal, the place is 0 for every number.</li>
<li>In a class that extends this one, <code>min</code> and <code>max</code> are the ends of the scale and hide the functions of the same name.</li>
</ul>
</html>"));
end Scaling;
