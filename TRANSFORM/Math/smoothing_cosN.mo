within TRANSFORM.Math;
function smoothing_cosN "Smoothing using a*cos(x)^n base function"
  input Real x "Value of interest (i.e. x - x_t)";
  input Real deltax "Transition width";
  input Integer n=2 "Power of the cosine, 1 to 4";
  output Real y "Sigmoid result";
protected
  Real phi=max(-0.5, min(0.5, x/deltax))*Modelica.Constants.pi "Angle, limited to the step";
  Real a;
  Real b;
algorithm
  if n == 1 then
    a := -0.5;
    b := 0.5;
    y := a*sin(phi) + b;
  elseif n == 2 then
    a := -2/Modelica.Constants.pi;
    b := 0.5;
    y := a*(0.5*cos(phi)*sin(phi) + 0.5*phi) + b;
  elseif n == 3 then
    a := -0.75;
    b := 0.5;
    y := a*(1/3*cos(phi)^2*sin(phi) + 2/3*sin(phi)) + b;
  elseif n == 4 then
    a := -8/(3*Modelica.Constants.pi);
    b := 0.5;
    y := a*(0.25*cos(phi)^3*sin(phi) + 3/8*cos(phi)*sin(phi) + 3/8*phi) + b;
  else
    assert(false, "Provided n value is not supported");
  end if;
  annotation (smoothOrder=n - 1, Documentation(info="<html>
<p>Smooth change from 1 to 0 while <code>x</code> goes from <code>-deltax/2</code> to <code>deltax/2</code> [Richter2008]. Outside, the result is 1 or 0. To go from one law to another, use <a href=\"modelica://TRANSFORM.Math.spliceCosN\">spliceCosN</a>.</p>
<h4>Equations</h4>
<p>The slope follows a power of the cosine. The factor <code>a</code> is chosen so that the change is 1:</p>
<pre>phi = pi*x/deltax
y = 1/2 - a*(integral of cos(phi)^n from 0 to phi)</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>n</code> is 1, 2, 3 or 4. Another value stops the run.</li>
<li>The first <code>n</code> derivatives are continuous. A tool may differentiate the function <code>n - 1</code> times.</li>
<li><code>deltax</code> is the whole width of the step and must be greater than zero.</li>
</ul>
<h4>References</h4>
<p>[Richter2008] Richter, C. <i>Proposal of New Object-Oriented Equation-Based Model Libraries for Thermodynamic Systems</i>, dissertation, Technical University of Braunschweig, 2008.</p>
</html>"));
end smoothing_cosN;
