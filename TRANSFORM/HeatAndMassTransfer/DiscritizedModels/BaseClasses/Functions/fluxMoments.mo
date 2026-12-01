within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Functions;
function fluxMoments "Integrals of (volume fraction)^k * dx/A over a volume"
  extends Modelica.Icons.Function;
  input SI.Area A_a "Area of the lower face";
  input SI.Area A_b "Area of the upper face";
  input SI.Volume V "Volume";
  input SI.Length dlength "Length of the volume";
  output Real J[4](each unit="1/m") "Integrals for k = 0, 1, 2, 3";
protected
  constant Real x[6]={-0.932469514203152,-0.661209386466265,-0.238619186083197,0.238619186083197,0.661209386466265,0.932469514203152}
    "Gauss points";
  constant Real w[6]={0.171324492379170,0.360761573048139,0.467913934572691,0.467913934572691,0.360761573048139,0.171324492379170}
    "Gauss weights";
  SI.Area m "Mean area";
  SI.Area b;
  SI.Area c;
  SI.Area A "Area at s";
  Real s "Position as a fraction of the length";
  Real f "Volume fraction below s";
  Real d "Weight times dx/A";
algorithm
  // A(s) = A_a + b*s + c*s^2 has the two face areas and the mean area: this profile is exact for a plane, cylinder and sphere; the Gauss sum is accurate unless the inner radius is very small
  m := V/dlength;
  c := 3*(A_a + A_b) - 6*m;
  b := A_b - A_a - c;
  J := zeros(4);
  // Two halves, because 1/A varies most near a small face
  for half in 0:1 loop
    for k in 1:6 loop
      s := 0.5*half + 0.25*(1 + x[k]);
      f := s*(A_a + s*(0.5*b + c*s/3))/m;
      A := A_a + s*(b + c*s);
      assert(A > 0, "The area inside a volume is not positive: a face area is more than three times the mean area (Vs/dlengths). Check the geometry.");
      d := 0.25*w[k]*dlength/A;
      J[1] := J[1] + d;
      J[2] := J[2] + d*f;
      J[3] := J[3] + d*f^2;
      J[4] := J[4] + d*f^3;
    end for;
  end for;
  annotation (Inline=false, Documentation(info="<html>
<h4>Purpose</h4>
<p>Four integrals over one volume that describe how its area changes from the lower to the upper face. <code>parabolicFluxWeights</code> builds the temperature drop of a step from them.</p>
<h4>Arguments and result</h4>
<ul>
<li><code>A_a</code>, <code>A_b</code> [m2]: area of the lower and of the upper face. Either may be zero.</li>
<li><code>V</code> [m3] and <code>dlength</code> [m]: volume, and length from the lower to the upper face; both greater than zero.</li>
<li><code>J[4]</code> [1/m]: the integrals for k = 0, 1, 2, 3, in this order.</li>
</ul>
<h4>Method</h4>
<p>With <code>x</code> from 0 to <code>L = dlength</code> along the volume, <code>A(x)</code> the area and <code>f(x)</code> the part of the volume below <code>x</code> (0 at the lower face, 1 at the upper face):</p>
<pre>
f(x)     = (integral of A from 0 to x)/V
J[k + 1] = integral of f(x)^k/A(x) dx from 0 to L,   k = 0, 1, 2, 3
</pre>
<p>The area is a parabola in <code>s = x/L</code>. Three conditions fix it: the area of the lower face, the area of the upper face, and the volume.</p>
<pre>
A(s) = A_a + b*s + c*s^2
m    = V/L                    (mean area)
c    = 3*(A_a + A_b) - 6*m
b    = A_b - A_a - c
f(s) = s*(A_a + b*s/2 + c*s^2/3)/m
</pre>
<p>The integrals are Gauss sums with six points in each half of the volume: two halves, because 1/A varies most near a small face.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The area profile is exact for a plane, a cylinder and a sphere. Other shapes get the parabola that has the same face areas and volume.</li>
<li>For a constant area the sums are exact. Otherwise they are accurate as long as the area does not change by a very large factor within one volume.</li>
<li>If a face has zero area, <code>J[1]</code> (k = 0) has no finite value. The function returns a number that means nothing. <code>parabolicFluxWeights</code> uses it only for a temperature held at a port whose face has no area. <code>J[2]</code> to <code>J[4]</code> are finite if the zero face is the lower one. If the upper face is the zero one, the differences <code>J[k] - J[k + 1]</code> are finite, and the caller uses those.</li>
<li>If the area inside the volume is not positive, the run stops. This happens when a face area is more than about three times the mean area.</li>
</ul>
<h4>Examples</h4>
<p>Plane, <code>A = 2 m2</code> and <code>L = 0.3 m</code> (<code>V = 0.6 m3</code>): <code>f = s</code>, so <code>J[k + 1] = L/(A*(k + 1))</code>.</p>
<pre>
fluxMoments(2, 2, 0.6, 0.3) = {0.15, 0.075, 0.05, 0.0375}
</pre>
<p>Solid rod divided into one volume, outer area <code>0.2 m2</code> and radius <code>0.1 m</code> (<code>V = 0.2*0.1/2 = 0.01 m3</code>): <code>A = 0.2*s</code> and <code>f = s^2</code>, so for k &gt; 0 <code>J[k + 1] = 0.1/(0.2*2*k)</code>.</p>
<pre>
fluxMoments(0, 0.2, 0.01, 0.1) = {no finite value, 0.25, 0.125, 0.08333}
</pre>
</html>"));
end fluxMoments;
