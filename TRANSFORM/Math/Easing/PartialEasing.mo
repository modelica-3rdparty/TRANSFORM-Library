within TRANSFORM.Math.Easing;
partial function PartialEasing "Base function of a smooth step"
  extends TRANSFORM.Icons.Function;
  input Real pos "Returned value for x-deltax >= 0";
  input Real neg "Returned value for x+deltax <= 0";
  input Real x "Function argument";
  input Real deltax=1 "Half the width of the step";

  output Real y "Smoothed result";
  annotation (Documentation(info="<html>
<p>Base of the easing functions, smooth steps of different shapes. The result goes from <code>neg</code> to <code>pos</code> while <code>x</code> goes from <code>-deltax</code> to <code>deltax</code>, and is constant outside. Each family has a shape <code>f(s)</code> with <code>f(0) = 0</code> and <code>f(1) = 1</code>, and three functions that use it at the start, at the end or at both ends of the step.</p>
<h4>Equations</h4>
<pre>s = (x/deltax + 1)/2
easeIn:    y = neg + (pos - neg)*f(s)
easeOut:   y = neg + (pos - neg)*(1 - f(1 - s))
easeInOut: y = neg + (pos - neg)*f(2*s)/2             for s &lt; 1/2
           y = neg + (pos - neg)*(1 - f(2 - 2*s)/2)   for s &gt;= 1/2</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>deltax</code> is half the width of the step and must be greater than zero.</li>
<li><code>easeIn</code> has a corner at <code>x = deltax</code> and <code>easeOut</code> at <code>x = -deltax</code>: the slope jumps there. <code>easeInOut</code> has no corner at the ends.</li>
<li>The families <code>Back</code> and <code>Elastic</code> go beyond <code>neg</code> and <code>pos</code>. Do not use them for a value that has a limit, such as a valve opening. The others stay between the two.</li>
</ul>
</html>"));
end PartialEasing;
