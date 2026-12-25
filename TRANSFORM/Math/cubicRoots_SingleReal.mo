within TRANSFORM.Math;
function cubicRoots_SingleReal
  "Returns a single real root within the user defined range for a cubic equation (a*x^3+b*x^2+c*x+d=0)"
  input Real a;
  input Real b;
  input Real c;
  input Real d;
  input Real u_min "Lower bound of search interval";
  input Real u_max "Upper bound of search interval";
  output Real u "Value of real root";
protected
  Real[3] reRoots "Real parts of the roots";
  Real[3] imRoots "Imaginary parts of the roots";
  Real nRoots "Number of distinct real solutions expected";
  Integer found=0 "Number of roots found in interval";
  Real tol "Rounding of a root at a bound";
algorithm
  u :=0;
  // The size of the roots sets the rounding, not that of the bounds, which can be infinite
  tol :=1e-13*max({abs(b/a),sqrt(abs(c/a)),abs(d/a)^(1/3)});
  (,nRoots,reRoots,imRoots) :=TRANSFORM.Math.ComplexMath.ccubicRoots(
    a=a,
    b=b,
    c=c,
    d=d);
  for i in 1:3 loop
    if (nRoots <> 1 or abs(imRoots[i]) < Modelica.Constants.eps) and reRoots[i] >= u_min - tol and reRoots[i] <= u_max + tol then
      found :=found + 1;
      u :=reRoots[i];
    end if;
  end for;
  assert(found==1, String(found) + " real roots found in the interval: "
         + String(u_min) + " <= u <= " + String(u_max)
         + ". Redefine bounds so only one root is bounded.");
  u :=min(u_max, max(u_min, u));
  annotation (Documentation(info="<html>
<p>Returns only one real root between the bounds specified by the user. The bounds belong to the interval. If it holds no root or more than one, equal roots included, the run stops.</p>
</html>"));
end cubicRoots_SingleReal;
