within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase;
function fRe2_Laminar_Local_Developed_MultipleShapes
  "f*Re^2 | Laminar | Local | Fully Developed | Specify Shape"
  input SI.ReynoldsNumber Re "Reynolds number";
  input String shape = "Circle" "Geometry shape" annotation(choices(choice= "Circle",choice= "Rectangle",choice= "Ellipse",choice= "Isosceles Triangle"));
  input SItf.NonDim ab = 1 "Ratio of major to minor length (only for rectangle and ellipse)";
  input SI.Angle theta = Modelica.Units.Conversions.from_deg(10) "Angle between the two equal sides (only for triangle)";
  output SItf.NonDim fRe2 "Friction factor*Re^2";
protected
  constant Real pi = Modelica.Constants.pi;
  SItf.NonDim r = min(ab, 1/ab) "Ratio of the short to the long side";
  // Triangle: f*Re from the laminar velocity field in the section
  SI.Angle data_theta[12] = Modelica.Units.Conversions.from_deg({0,10,20,30,40,50,60,80,100,120,150,180});
  SItf.NonDim data_fRe[12] = {48,49.90,51.29,52.26,52.89,53.23,53.33,52.99,52.13,50.95,49.07,48};
  // Ellipse: arithmetic-geometric mean for the perimeter
  Real a, b, c, s;
algorithm
  if shape == "Circle" then
    fRe2 :=64*Re;
  elseif shape == "Rectangle" then
    fRe2 :=96/((1 + r)^2*(1 - 192*r/pi^5*sum(tanh(n*pi/(2*r))/n^5 for n in 1:2:19)))*Re;
  elseif shape == "Ellipse" then
    a :=1;
    b :=r;
    s :=1 - (1 - r^2)/2;
    for n in 1:7 loop
      c :=(a - b)/2;
      b :=sqrt(a*b);
      a :=a - c;
      s :=s - 2^(n - 1)*c^2;
    end for;
    // 2*a/s is pi/E, with the complete elliptic integral E of the second kind
    fRe2 :=8*(1 + r^2)*(2*a/s)^2*Re;
  elseif shape == "Isosceles Triangle" then
    fRe2 :=TRANSFORM.Math.interpolate_wLimit(
      data_theta,
      data_fRe,
      theta,
      useBound=true)*Re;
  else
    assert(false,"Shape for friction factor not recognized");
  end if;
  annotation (Documentation(info="<html>
<p>Friction factor times the square of the Reynolds number for developed laminar flow in a circular, rectangular, elliptical or triangular section. The pressure loss of a pipe is <code>fRe2*length*mu^2/(2*rho*D^3)</code>, where <code>D</code> and the Reynolds number are based on the hydraulic diameter, four times the area over the wetted perimeter.</p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>shape</code> must be one of the four names, spelled as in the list of choices.</li>
<li><code>ab</code> may be given as long over short side or the other way round.</li>
<li>The rectangle and the ellipse are exact [Shah1978]. The triangle is read from a table over <code>theta</code>; its two sides next to <code>theta</code> are equal.</li>
</ul>
<h4>References</h4>
<p>[Shah1978] Shah, R. K. and London, A. L. <i>Laminar Flow Forced Convection in Ducts</i>. Academic Press, 1978.</p>
</html>"));
end fRe2_Laminar_Local_Developed_MultipleShapes;
