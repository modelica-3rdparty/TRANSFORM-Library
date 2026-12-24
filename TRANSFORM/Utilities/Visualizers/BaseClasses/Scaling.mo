within TRANSFORM.Utilities.Visualizers.BaseClasses;
partial model Scaling "Base model that scales a value to the range 0 to 1"
  parameter Real min=0 "Value shown as 0";
  parameter Real max=1 "Value shown as 1";
  Real unScaled(min=0, max=1) "Value on the scale from 0 to 1";
  Real scaled=unScaled*(max - min) + min "Value to show";
  annotation (Documentation(info="<html>
<p>Base of displays of one value. It gives the position of <code>scaled</code> between <code>min</code> and <code>max</code> as a fraction: <code>unScaled</code> is 0 at <code>min</code> and 1 at <code>max</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>min</code> and <code>max</code> must differ.</li>
<li>Outside the range <code>unScaled</code> is below 0 or above 1. A tool may report this, and the run goes on.</li>
</ul>
</html>"));
end Scaling;
