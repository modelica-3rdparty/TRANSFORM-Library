within TRANSFORM.Math;
function spliceCosN "Smoothing algorithm using the cos^N function"
  extends TRANSFORM.Icons.Function;
  input Real pos "Returned value for x >= deltax/2";
  input Real neg "Returned value for x <= -deltax/2";
  input Real x "Value of interest (i.e. x - x_t)";
  input Real deltax=1 "Transition width";
  input Integer n=2 "Power of the cosine, 1 to 4";
  output Real y "Smoothed result";
protected
  Real t;
  Real t_lim;
  Real phi=max(-0.5, min(0.5, x/deltax))*Modelica.Constants.pi "Angle, limited to the step";
  Real a;
  Real b;
algorithm
  if n == 1 then
    a := -0.5;
    b := 0.5;
    t := a*sin(phi) + b;
  elseif n == 2 then
    a := -2/Modelica.Constants.pi;
    b := 0.5;
    t := a*(0.5*cos(phi)*sin(phi) + 0.5*phi) + b;
  elseif n == 3 then
    a := -0.75;
    b := 0.5;
    t := a*(1/3*cos(phi)^2*sin(phi) + 2/3*sin(phi)) + b;
  elseif n == 4 then
    a := -8/(3*Modelica.Constants.pi);
    b := 0.5;
    t := a*(0.25*cos(phi)^3*sin(phi) + 3/8*cos(phi)*sin(phi) + 3/8*phi) + b;
  else
    assert(false, "Provided n value is not supported");
  end if;
  t_lim := max(min(t, 1), 0);
  y := (1 - t_lim)*pos + t_lim*neg;
  annotation (smoothOrder=4, Documentation(info="<html>
<p>Smooth change from <code>neg</code> to <code>pos</code> while <code>x</code> goes from <code>-deltax/2</code> to <code>deltax/2</code>. Outside, the result is <code>neg</code> or <code>pos</code>. Both may depend on <code>x</code>, so two laws can be joined.</p>
<h4>Equations</h4>
<p>The slope of the change follows <code>cos(pi*x/deltax)^n</code>:</p>
<pre>y = neg + (pos - neg)*(1 - smoothing_cosN(x, deltax, n))</pre>
<p>with <a href=\"modelica://TRANSFORM.Math.smoothing_cosN\">smoothing_cosN</a>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>n</code> is 1, 2, 3 or 4. Another value stops the run.</li>
<li>The first <code>n</code> derivatives are continuous. The function lets a tool differentiate it four times, whatever <code>n</code>: do not use a derivative above the <code>n</code>-th.</li>
<li><code>deltax</code> is the whole width of the step and must be greater than zero.</li>
</ul>
</html>"));
end spliceCosN;
