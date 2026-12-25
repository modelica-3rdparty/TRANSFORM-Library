within TRANSFORM.Math;
function besselJ
  extends TRANSFORM.Icons.Function;
  import gamma = TRANSFORM.Math.gamma_Lanczos;
  input Real k "Bessel order";
  input Real x "Value in Jk(x)";
  input Real tolerance = 1e-6 "Not used, kept so that calls with three inputs still work";
  output Real Jk "Bessel function Jk(x) (order k) value";
protected
  constant Real x_tiny = 1e-150 "Below it a step of the recurrence could overflow; J of an order above 2 is then below 1e-300";
  Integer n "Index in the normalising sum";
  Real a "Fraction of the order, k - floor(k)";
  Real w "gamma(a + n)/n!";
  constant Real bigNo = 1e10 "Rescaling threshold of the downward recurrence";
  Integer m "Integer order |k|";
  Integer mStart "Start order of the downward recurrence";
  Real ax "|x|";
  Real t "Polynomial variable";
  Real f "Modulus f_0 or f_1";
  Real theta "Phase theta_0 or theta_1";
  Real J_m "J of order j-1 (upward) or j+1 (downward)";
  Real J_j "J of order j";
  Real J_p "J of order j+1 (upward) or j-1 (downward)";
  Real J_n "Unnormalised J of order m (downward)";
  Real J_sum "Unnormalised sum of J of even order (downward)";
algorithm
  assert(abs(k) <= 1e6, "besselJ: the order must be between -1e6 and 1e6");
  if k == floor(k) then
    // Integer order
    m := integer(abs(k));
    ax := abs(x);
    if ax == 0 or m >= 2 and ax < x_tiny then
      Jk := if m == 0 then 1.0 else 0.0;
    elseif m <= 1 or ax > m then
      if ax <= 3 then
        t := (ax/3)^2;
        // J0 and J1: Abramowitz and Stegun 9.4.1 and 9.4.4
        J_m := 1 + t*(-2.2499997 + t*(1.2656208 + t*(-0.3163866 + t*(0.0444479
           + t*(-0.0039444 + t*0.0002100)))));
        J_j := ax*(0.5 + t*(-0.56249985 + t*(0.21093573 + t*(-0.03954289 + t*(
          0.00443319 + t*(-0.00031761 + t*0.00001109))))));
      else
        t := 3/ax;
        // J0 and J1: Abramowitz and Stegun 9.4.3 and 9.4.6
        f := 0.79788456 + t*(-0.00000077 + t*(-0.00552740 + t*(-0.00009512 + t*(
          0.00137237 + t*(-0.00072805 + t*0.00014476)))));
        theta := ax - 0.78539816 + t*(-0.04166397 + t*(-0.00003954 + t*(
          0.00262573 + t*(-0.00054125 + t*(-0.00029333 + t*0.00013558)))));
        J_m := f*cos(theta)/sqrt(ax);
        f := 0.79788456 + t*(0.00000156 + t*(0.01659667 + t*(0.00017105 + t*(-0.00249511
           + t*(0.00113653 + t*(-0.00020033))))));
        theta := ax - 2.35619449 + t*(0.12499612 + t*(0.00005650 + t*(-0.00637879
           + t*(0.00074348 + t*(0.00079824 + t*(-0.00029166))))));
        J_j := f*cos(theta)/sqrt(ax);
      end if;
      // Upward recurrence J_(j+1) = 2*j/x*J_j - J_(j-1), stable for x > order
      if m == 0 then
        Jk := J_m;
      else
        for j in 1:m - 1 loop
          J_p := 2*j/ax*J_j - J_m;
          J_m := J_j;
          J_j := J_p;
        end for;
        Jk := J_j;
      end if;
    else
      // Miller's downward recurrence J_(j-1) = 2*j/x*J_j - J_(j+1), started
      // well above the order and normalised by J_0 + 2*sum(J_2k) = 1
      mStart := 2*div(m + integer(sqrt(160*m)), 2);
      J_m := 0;
      J_j := 1;
      J_n := 0;
      J_sum := 0;
      for j in mStart:-1:1 loop
        J_p := 2*j/ax*J_j - J_m;
        J_m := J_j;
        J_j := J_p;
        if abs(J_j) > bigNo then
          f := abs(J_j);
          J_j := J_j/f;
          J_m := J_m/f;
          J_n := J_n/f;
          J_sum := J_sum/f;
        end if;
        if mod(j, 2) == 1 then
          J_sum := J_sum + J_j;
        end if;
        if j == m then
          J_n := J_m;
        end if;
      end for;
      Jk := J_n/(2*J_sum - J_j);
    end if;
    // J_n(-x) = (-1)^n J_n(x) and J_(-n)(x) = (-1)^n J_n(x)
    if mod(m, 2) == 1 and (x < 0 and k >= 0 or x >= 0 and k < 0) then
      Jk := -Jk;
    end if;
  else
    // Order k = m + a with 0 < a < 1: the same downward recurrence, normalised by 9.1.87,
    // (x/2)^a = sum((a + 2*n)*gamma(a + n)/n!*J_(a+2n) for n = 0, 1, ...). Below order 0 it goes on, stable, to negative orders.
    assert(x > 0 or x == 0 and k > 0, "besselJ: x must be > 0 where the order is not a whole number (0 is allowed for a positive order)");
    assert(x <= 1e6, "besselJ: x must be <= 1e6 where the order is not a whole number");
    assert(x >= x_tiny or k > 0, "besselJ: x is too small for a negative order that is not a whole number");
    m := integer(floor(k));
    a := k - m;
    if x < x_tiny then
      Jk := if k > 3 or x == 0 then 0 else (0.5*x)^k/gamma(k + 1);
    else
      mStart := max(abs(m), integer(ceil(x)));
      mStart := 2*div(mStart + integer(sqrt(160*mStart)), 2) + 2;
      w := gamma(a);
      for j in 1:div(mStart, 2) loop
        w := w*(a + (j - 1))/j;
      end for;
      J_m := 0;
      J_j := 1;
      J_n := 0;
      J_sum := (a + mStart)*w;
      for j in mStart:-1:min(m, 0) + 1 loop
        J_p := 2*(a + j)/x*J_j - J_m;
        J_m := J_j;
        J_j := J_p;
        if abs(J_j) > bigNo then
          f := abs(J_j);
          J_j := J_j/f;
          J_m := J_m/f;
          J_n := J_n/f;
          J_sum := J_sum/f;
        end if;
        if j > 0 and mod(j, 2) == 1 then
          n := div(j, 2);
          w := w*(n + 1)/(a + n);
          J_sum := J_sum + (a + 2*n)*w*J_j;
        end if;
        if j - 1 == m then
          J_n := J_j;
        end if;
      end for;
      assert(abs(J_sum) > 1e-280, "besselJ: the result is larger than about 1e280");
      Jk := (0.5*x)^a*J_n/J_sum;
    end if;
  end if;
  annotation (Documentation(info="<html>
<p>Bessel function of the first kind, J_k(x), for any order.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>With an order that is a whole number, also a negative one, <code>x</code> may have any sign. The error is below 1e-6.</li>
<li>With another order <code>x</code> must be positive, because the function is not real for a negative <code>x</code>, and at most 1e6; 0 is allowed for a positive order. The relative error is about 1e-12, near the upper limit of <code>x</code> 1e-11, and larger only near a zero of the function.</li>
<li>Outside these limits, and where the result of a negative order is larger than about 1e280, the run stops with a message.</li>
<li>The time for a call grows with the larger one of <code>x</code> and <code>|k|</code>.</li>
</ul>
<h4>Implementation</h4>
<p>For whole orders J_0 and J_1 are the polynomial approximations 9.4.1 and 9.4.4 (|x| &le; 3) and 9.4.3 and 9.4.6 (|x| &gt; 3) of [Abramowitz1964]. Higher orders come from the upward recurrence 9.1.27 where |x| &gt; k and otherwise from the downward recurrence of Miller, normalized by 9.1.46, with J_k(-x) = J_(-k)(x) = (-1)^k J_k(x). Other orders come from the same downward recurrence, normalized by 9.1.87. For a negative one the recurrence goes on below order 0, which is stable, because the function grows there.</p>
<h4>References</h4>
<p>[Abramowitz1964] Abramowitz, M. and Stegun, I. A. <i>Handbook of Mathematical Functions</i>. National Bureau of Standards, 1964, chapter 9.</p>
</html>"));
end besselJ;
