within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses;
function fluxMoments "Integrals of (volume fraction)^k * dx/A over a volume"
  extends Modelica.Icons.Function;
  input SI.Area A_a "Area of the lower face";
  input SI.Area A_b "Area of the upper face";
  input SI.Volume V "Volume";
  input SI.Length dlength "Length of the volume";
  output Real J0(unit="1/m") "k = 0";
  output Real J1(unit="1/m") "k = 1";
  output Real J2(unit="1/m") "k = 2";
  output Real J3(unit="1/m") "k = 3";
protected
  constant Real x[6]={-0.932469514203152,-0.661209386466265,-0.238619186083197,0.238619186083197,0.661209386466265,0.932469514203152}
    "Gauss points";
  constant Real w[6]={0.171324492379170,0.360761573048139,0.467913934572691,0.467913934572691,0.360761573048139,0.171324492379170}
    "Gauss weights";
  Real m "Mean area";
  Real b;
  Real c;
  Real s "Position as a fraction of the length";
  Real f "Volume fraction below s";
  Real d "Weight times dx/A";
algorithm
  // A(s) = A_a + b*s + c*s^2 has the two face areas and the mean area: this profile is exact for a plane, cylinder and sphere; the Gauss sum is accurate unless the inner radius is very small
  m := V/dlength;
  c := 3*(A_a + A_b) - 6*m;
  b := A_b - A_a - c;
  J0 := 0;
  J1 := 0;
  J2 := 0;
  J3 := 0;
  // Two halves, because 1/A varies most near a small face
  for half in 0:1 loop
    for k in 1:6 loop
      s := 0.5*half + 0.25*(1 + x[k]);
      f := s*(A_a + s*(0.5*b + c*s/3))/m;
      assert(A_a + s*(b + c*s) > 0, "The area inside a volume is not positive: a face area is more than three times the mean area (Vs/dlengths). Check the geometry.");
      d := 0.25*w[k]*dlength/(A_a + s*(b + c*s));
      J0 := J0 + d;
      J1 := J1 + d*f;
      J2 := J2 + d*f^2;
      J3 := J3 + d*f^3;
    end for;
  end for;
  annotation (Inline=false);
end fluxMoments;
