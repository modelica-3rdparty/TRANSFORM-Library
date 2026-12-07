within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation.Internal;
function Re_of_fLDplusK_Re2
  "Reynolds number from the modified loss coefficient (fL/D+K)*Re^2 = A*Re^2 + B*Re^(2-C)"
  extends Modelica.Icons.Function;
  input Real fLDplusK_Re2 "Modified loss coefficient (fL/D+K)*Re^2";
  input Real A "Constant part of the loss coefficient";
  input Real B "Factor of the Reynolds number dependent part of the loss coefficient";
  input Real C "Exponent of the Reynolds number in the loss coefficient";
  output SI.ReynoldsNumber Re "Reynolds number";
protected
  Real y "Natural logarithm of the Reynolds number";
  Real dy "Newton step of y";
  Real t1 "A*Re^2";
  Real t2 "B*Re^(2-C)";
  Integer iter "Number of Newton steps";
algorithm
  assert(A >= 0 and B >= 0 and A + B > 0 and C < 2,
    "Reynolds relation fL/D+K = A + B*Re^(-C) needs A >= 0, B >= 0, A + B > 0 and C < 2");
  if fLDplusK_Re2 <= 0 then
    Re := 0;
  elseif A <= 0 then
    Re := (fLDplusK_Re2/B)^(1/(2 - C));
  elseif B <= 0 then
    Re := sqrt(fLDplusK_Re2/A);
  else
    // Newton's method on y = log(Re): log(A*Re^2 + B*Re^(2-C)) is convex in y with a slope
    // between 2 and 2-C, so the steps fall monotonically to the root from this start, the
    // smaller of the two one-term solutions, which lies above it.
    y := min(0.5*log(fLDplusK_Re2/A), log(fLDplusK_Re2/B)/(2 - C));
    dy := 1;
    iter := 0;
    while abs(dy) > 1e-13 and iter < 100 loop
      t1 := A*exp(2*y);
      t2 := B*exp((2 - C)*y);
      dy := log((t1 + t2)/fLDplusK_Re2)*(t1 + t2)/(2*t1 + (2 - C)*t2);
      y := y - dy;
      iter := iter + 1;
    end while;
    Re := exp(y);
  end if;
  annotation (derivative(zeroDerivative=A, zeroDerivative=B, zeroDerivative=C)=Re_of_fLDplusK_Re2_der,
    Documentation(info="<html>
<p>Inverse of the Reynolds relation of <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation\">LaminarTurbulent_ReynoldsRelation</a>: returns the Reynolds number Re &ge; 0 that solves</p>
<p>(fL/D+K)&middot;Re<sup>2</sup> = A&middot;Re<sup>2</sup> + B&middot;Re<sup>2-C</sup></p>
<p>The right side rises monotonically from zero with Re for A &ge; 0, B &ge; 0, A + B &gt; 0 and C &lt; 2; other values stop the simulation with a message. With A = 0 or B = 0 the solution is explicit. Otherwise it is found by Newton's method on the logarithm of Re, which converges from the start used here for every value in that range.</p>
</html>"));
end Re_of_fLDplusK_Re2;
