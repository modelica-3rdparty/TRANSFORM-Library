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
  Real[3] reRoots "Real roots";
  Real nRoots "Number of distinct real solutions expected";
  Integer found=0 "Number of different roots found in interval";
  Real tol=1e-10*max(abs(u_min), abs(u_max)) "Rounding of a root at a bound";
algorithm
  u :=0;
  (reRoots,nRoots) :=TRANSFORM.Math.cubicRoots_Real(
    a=a,
    b=b,
    c=c,
    d=d);
  for i in 1:3 loop
    if reRoots[i] >= u_min - tol and reRoots[i] <= u_max + tol then
      if found == 0 or abs(reRoots[i] - u) > tol then
        found :=found + 1;
      end if;
      u :=reRoots[i];
    end if;
  end for;
  assert(found==1, String(found) + " real roots found in the interval: "
         + String(u_min) + " <= u <= " + String(u_max)
         + ". Redefine bounds so only one root is bounded.");
  u :=min(u_max, max(u_min, u));
  annotation (Documentation(info="<html>
<p>Returns only one real root between the bounds specified by the user. The bounds belong to the interval; equal roots count as one.</p>
</html>"));
end cubicRoots_SingleReal;
