within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses;
function parabolicFluxWeights "Temperature drop over one step of a line of volumes, for a heat flow that is a parabola in the volume coordinate"
  extends Modelica.Icons.Function;
  input SI.Volume vf[:] "Volume below each face";
  input Integer F "Face that the step crosses";
  input Integer p "First of the faces whose flow rates are used";
  input Integer last "Last of the faces whose flow rates are used";
  input Boolean hasL "= true if the step starts in a volume, false if it starts at a port";
  input Boolean faceL "= true if the left temperature is at the lower face of its volume, false if it is the volume average";
  input SI.Volume V_L "Left volume";
  input Real JL[4](each unit="1/m") "Moments of the left volume";
  input Boolean hasR "= true if the step ends in a volume, false if it ends at a port";
  input Boolean faceR "= true if the right temperature is at the upper face of its volume, false if it is the volume average";
  input SI.Volume V_R "Right volume";
  input Real JR[4](each unit="1/m") "Moments of the right volume";
  input Boolean isClosed "= true if the line is closed on itself";
  input Boolean zeroA "= true if no flow crosses face 1 (zero area)";
  input Boolean zeroB "= true if no flow crosses face [end] (zero area)";
  output Real w1(unit="1/m") "Temperature drop times conductivity per heat flow rate at face p";
  output Real w2(unit="1/m") "The same for face p + 1";
  output Real w3(unit="1/m") "The same for face p + 2";
protected
  Integer n=size(vf, 1) - 1;
  Real vn[3] "Volume coordinate of the points of the parabola";
  Integer id[3] "Face of a point: 1, 2, 3 for p, p + 1, p + 2; 0 for a face with no heat flow";
  Integer nn "Number of points";
  Real base "Origin of the volume coordinate";
  Real v0;
  Real I[3] "Integrals of the weight times powers of the volume coordinate";
  Real m[3] "Moments of one volume";
  Real l "Weight of one point";
algorithm
  nn := 0;
  vn := zeros(3);
  id := zeros(3);
  if isClosed then
    nn := 3;
    vn[1] := 0;
    vn[2] := V_L;
    vn[3] := V_L + V_R;
    id[1] := 1;
    id[2] := 2;
    id[3] := 3;
    base := 0;
  else
    for k in p:last loop
      nn := nn + 1;
      vn[nn] := vf[k];
      id[nn] := k - p + 1;
    end for;
    if zeroA and p == 2 and nn < 3 then
      nn := nn + 1;
      vn[nn] := vf[1];
      id[nn] := 0;
    end if;
    if zeroB and last == n and nn < 3 then
      nn := nn + 1;
      vn[nn] := vf[n + 1];
      id[nn] := 0;
    end if;
    base := vn[1];
    for k in 1:nn loop
      if id[k] == 0 then
        base := vn[k];
      end if;
    end for;
    for k in 1:nn loop
      vn[k] := vn[k] - base;
    end for;
  end if;
  I := zeros(3);
  for side in 1:2 loop
    if (side == 1 and hasL) or (side == 2 and hasR) then
      for k in 1:3 loop
        // weight f (left) or 1 - f (right), or 1 for a temperature at the face
        m[k] := if side == 1 then (if faceL then JL[k] else JL[k + 1]) else (if faceR then JR[k] else JR[k] - JR[k + 1]);
      end for;
      v0 := (if isClosed then (if side == 1 then 0 else V_L) else (if side == 1 then vf[F - 1] else vf[F])) - base;
      I[1] := I[1] + m[1];
      I[2] := I[2] + v0*m[1] + (if side == 1 then V_L else V_R)*m[2];
      I[3] := I[3] + v0^2*m[1] + 2*v0*(if side == 1 then V_L else V_R)*m[2] + (if side == 1 then V_L else V_R)^2*m[3];
    end if;
  end for;
  w1 := 0;
  w2 := 0;
  w3 := 0;
  for q in 1:nn loop
    if id[q] > 0 then
      if nn == 1 then
        l := I[1];
      elseif nn == 2 then
        l := (I[2] - vn[3 - q]*I[1])/(vn[q] - vn[3 - q]);
      else
        l := (I[3] - (vn[mod(q, 3) + 1] + vn[mod(q + 1, 3) + 1])*I[2] + vn[mod(q, 3) + 1]*vn[mod(q + 1, 3) + 1]*I[1])
          /((vn[q] - vn[mod(q, 3) + 1])*(vn[q] - vn[mod(q + 1, 3) + 1]));
      end if;
      if id[q] == 1 then
        w1 := l;
      elseif id[q] == 2 then
        w2 := l;
      else
        w3 := l;
      end if;
    end if;
  end for;
  annotation (Inline=false, Documentation(info="<html>
<p>The volume coordinate is the volume between the first face and a position. A heat flow rate that is a parabola in it contains a heat source and heat storage that vary along the wall. The step between two volumes uses flow rates at inner faces only: with the flow rate of a port, a sudden change at the port would move the temperature of the next volume the wrong way.</p>
</html>"));
end parabolicFluxWeights;
