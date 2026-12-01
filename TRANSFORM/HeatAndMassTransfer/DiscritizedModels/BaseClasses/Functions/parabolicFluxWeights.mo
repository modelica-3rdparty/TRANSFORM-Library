within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Functions;
function parabolicFluxWeights "Temperature drop over one step of a line of volumes, for a heat flow that is a parabola in the volume coordinate"
  extends Modelica.Icons.Function;
  input SI.Volume vf[:] "Volume below each face";
  input Real J[size(vf, 1) - 1,4](each unit="1/m") "Moments of each volume, from fluxMoments";
  input Integer F "Face that the step crosses";
  input Boolean exposeState_a "= true if the state of volume [1] is at face 1";
  input Boolean exposeState_b "= true if the state of volume [end] is at face [end]";
  input Boolean isClosed "= true if the line is closed on itself";
  input Boolean zeroA "= true if no flow crosses face 1 (zero area)";
  input Boolean zeroB "= true if no flow crosses face [end] (zero area)";
  output Real w[size(vf, 1) - (if exposeState_a then 1 else 0) - (if exposeState_b then 1 else 0)](each unit="1/m")
    "Temperature drop times conductivity per flow rate of each step";
protected
  Integer n=size(vf, 1) - 1 "# of volumes";
  Integer iF=if exposeState_a then 1 else 0 "Face of step k is k + iF";
  Integer p "First of the faces whose flow rates are used";
  Integer last "Last of them";
  Integer iV "Volume on one side of the face";
  SI.Volume V "Its volume";
  Boolean atFace "= true if its temperature is at the end face, false if it is the volume average";
  SI.Volume vn[3] "Volume coordinate of the points of the parabola";
  Integer step[3] "Step whose flow rate is at a point; 0 for a face with no flow";
  Integer nn "Number of points";
  SI.Volume base "Origin of the volume coordinate";
  SI.Volume v0 "Volume coordinate of the lower face";
  Real I[3] "Integrals of the weight times powers of the volume coordinate";
  Real m[3] "Moments of one volume";
  Real l "Weight of one point";
algorithm
  // Points of the parabola; a face with an exposed state has no flow rate
  vn := zeros(3);
  step := zeros(3);
  if isClosed then
    nn := 3;
    for q in 1:3 loop
      // Faces 1 and n + 1 of a closed line are the same
      step[q] := F + q - 2 - iF;
      step[q] := if step[q] < 1 then step[q] + n elseif step[q] > n then step[q] - n else step[q];
    end for;
    vn[2] := vf[if F >= 2 then F else n + 1] - vf[if F >= 2 then F - 1 else n];
    vn[3] := vn[2] + vf[if F <= n then F + 1 else 2] - vf[if F <= n then F else 1];
    base := 0;
  else
    p := if F == 1 then 1 elseif F == n + 1 then max(1 + iF, n - 1) else max(2, min(F - 1, n - 2));
    last := min(p + 2, if F == n + 1 or (F == 1 and not exposeState_b) then n + 1 else n);
    // A state at a face without area: the point with no flow at that face must be used, so leave room for it
    if zeroA and exposeState_a and F == 2 then
      last := min(last, 3);
    end if;
    if zeroB and exposeState_b and F == n then
      p := max(p, n - 1);
    end if;
    nn := 0;
    for k in p:last loop
      nn := nn + 1;
      vn[nn] := vf[k];
      step[nn] := k - iF;
    end for;
    if zeroA and p == 2 and nn < 3 then
      nn := nn + 1;
      vn[nn] := vf[1];
      step[nn] := 0;
    end if;
    if zeroB and last == n and nn < 3 then
      nn := nn + 1;
      vn[nn] := vf[n + 1];
      step[nn] := 0;
    end if;
    base := vn[1];
    for k in 1:nn loop
      if step[k] == 0 then
        base := vn[k];
      end if;
    end for;
    for k in 1:nn loop
      vn[k] := vn[k] - base;
    end for;
  end if;
  // Integrals over the volume before the face (side 1) and after it (side 2); a port has none
  I := zeros(3);
  for side in 1:2 loop
    if isClosed or (if side == 1 then F >= 2 else F <= n) then
      iV := if side == 1 then (if F >= 2 then F - 1 else n) else (if F <= n then F else 1);
      V := vf[iV + 1] - vf[iV];
      atFace := not isClosed and (if side == 1 then iV == 1 and exposeState_a else iV == n and exposeState_b);
      for k in 1:3 loop
        // weight f (before) or 1 - f (after), or 1 for a temperature at the face
        m[k] := if atFace then J[iV, k] elseif side == 1 then J[iV, k + 1] else J[iV, k] - J[iV, k + 1];
      end for;
      v0 := if isClosed then (if side == 1 then 0 else vn[2]) else vf[iV] - base;
      I[1] := I[1] + m[1];
      I[2] := I[2] + v0*m[1] + V*m[2];
      I[3] := I[3] + v0^2*m[1] + 2*v0*V*m[2] + V^2*m[3];
    end if;
  end for;
  // Integral of the Lagrange polynomial of each point
  w := zeros(size(w, 1));
  for q in 1:nn loop
    if step[q] > 0 then
      if nn == 1 then
        l := I[1];
      elseif nn == 2 then
        l := (I[2] - vn[3 - q]*I[1])/(vn[q] - vn[3 - q]);
      else
        l := (I[3] - (vn[mod(q, 3) + 1] + vn[mod(q + 1, 3) + 1])*I[2] + vn[mod(q, 3) + 1]*vn[mod(q + 1, 3) + 1]*I[1])
          /((vn[q] - vn[mod(q, 3) + 1])*(vn[q] - vn[mod(q + 1, 3) + 1]));
      end if;
      w[step[q]] := w[step[q]] + l;
    end if;
  end for;
  annotation (Inline=false, Documentation(info="<html>
<h4>Purpose</h4>
<p>How the temperature drop over one step depends on the heat flow rates of the line: one row of the matrix <code>M</code> that <code>parabolicFluxMatrix</code> inverts. A line is a row of <code>n</code> volumes with the faces 1 to <code>n + 1</code>. A step is the heat flow across one face, between the temperatures on its two sides. An end face with an exposed state has no step.</p>
<h4>Arguments and result</h4>
<ul>
<li><code>vf[n + 1]</code> [m3]: volume below each face, from 0 at face 1 to the whole volume at face <code>n + 1</code>.</li>
<li><code>J[n,4]</code> [1/m]: integrals of each volume from <code>fluxMoments</code>.</li>
<li><code>F</code>: face that the step crosses, from 1 to <code>n + 1</code>, but not an end face with an exposed state.</li>
<li><code>exposeState_a</code>, <code>exposeState_b</code>: true if the temperature of the first (last) volume is the one at face 1 (face <code>n + 1</code>).</li>
<li><code>isClosed</code>: true if face 1 and face <code>n + 1</code> are the same face, as in a ring. Exactly one of the two states must then be exposed, with at least two volumes; the exposed state is an average like the others.</li>
<li><code>zeroA</code>, <code>zeroB</code>: true if face 1 (face <code>n + 1</code>) has zero area, so that no heat crosses it.</li>
<li><code>w[nFM]</code> [1/m]: weight of the flow rate of each step, <code>nFM = n + 1</code> minus the number of exposed ends. The drop is <code>lambda*(T_before - T_after) = w*Q</code>, positive in the direction of rising face number. At most three weights are not zero.</li>
</ul>
<h4>Method</h4>
<p>The volume coordinate <code>v</code> is the volume between face 1 and a position. In a wall with a constant heat source or a constant heat storage rate per volume, the heat flow is linear in <code>v</code>, for any shape of the wall. Here it is a parabola through the flow rates at up to three faces <code>q</code> at <code>v_q</code>, so that the source and the storage may vary along the wall:</p>
<pre>
Q(v)   = sum(l_q(v)*Q_q)
l_q(v) = product of (v - v_r)/(v_q - v_r) over the other points r
</pre>
<p>Heat conduction is <code>-lambda*A*dT/dx = Q(v)</code> with one conductivity for the step. Take the average of <code>T</code> over a volume, weighted with the volume. Between that average and a face of the volume the drop is</p>
<pre>
lambda*(T_average - T_face) = integral of f*Q/A dx         (volume before the face)
lambda*(T_face - T_average) = integral of (1 - f)*Q/A dx   (volume after the face)
</pre>
<p>where <code>f</code> is the part of that volume below <code>x</code>. A temperature held at an end face has the weight 1 instead, and a port has no volume and no integral. With <code>v = v0 + V*f</code> inside a volume whose lower face is at <code>v0</code>, all these integrals are sums of the <code>J</code> values. For the moments <code>m1, m2, m3</code> of a volume, with <code>m_k = J[k + 1]</code> before the face, <code>J[k] - J[k + 1]</code> after it and <code>J[k]</code> for a temperature at the face:</p>
<pre>
I1 = sum(m1)
I2 = sum(v0*m1 + V*m2)
I3 = sum(v0^2*m1 + 2*v0*V*m2 + V^2*m3)          (sums over the two volumes)
w_1 = (I3 - (v_2 + v_3)*I2 + v_2*v_3*I1)/((v_1 - v_2)*(v_1 - v_3))     and so on for w_2, w_3
</pre>
<h4>Which faces are used</h4>
<ul>
<li>A step between two volumes uses inner faces only (2 to <code>n</code>): the face of the step and its two neighbors, shifted to stay inside. The flow rate at a port may jump. If it were used here, a jump at the port would first move the temperature of a volume further inside the wrong way.</li>
<li>A step between a port and the end volume uses the port's face and the next two.</li>
<li>If fewer than three faces exist, the parabola becomes a straight line (two) or a constant (one).</li>
<li>A face with zero area has no heat flow. Where a step has fewer than three faces, or one of its temperatures is a state at that face, this is used as a point with <code>Q = 0</code>. The origin of <code>v</code> is put there, so that the integral of <code>fluxMoments</code> that has no finite value drops out.</li>
<li>In a closed line every step uses its face and the two neighbors around the ring.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>One conductivity for the whole step.</li>
<li>A temperature held at a port whose face has no area needs the integral that has no finite value; its weights mean nothing. Nothing should flow there.</li>
<li>A zero end area is a switch: the weights for a very small end area are not close to those for an area of exactly zero.</li>
<li>The volumes must be greater than zero.</li>
</ul>
<h4>Example</h4>
<p>Five plane volumes of 1 m2 and 1 m, no exposed state: <code>vf = {0, 1, 2, 3, 4, 5}</code> and every row of <code>J</code> is <code>{1, 1/2, 1/3, 1/4}</code>. Step across face 3: faces 2, 3 and 4 are used, with the volume coordinates 0, 1, 2 from face 2. Volume 2 before the face has <code>v0 = 0</code> and the moments 1/2, 1/3, 1/4. Volume 3 after it has <code>v0 = 1</code> and the moments 1/2, 1/6, 1/12.</p>
<pre>
I1 = 1/2 + 1/2 = 1
I2 = 1/3 + (1/2 + 1/6) = 1
I3 = 1/4 + (1/2 + 2/6 + 1/12) = 7/6
w(face 2) = (7/6 - 3*1 + 2*1)/2 = 1/12
w(face 3) = (7/6 - 2*1)/(-1)    = 5/6
w(face 4) = (7/6 - 1)/2         = 1/12
</pre>
<p>The result is <code>{0, 1/12, 5/6, 1/12, 0, 0}</code>. The sum is 1: with the same flow rate everywhere, the drop over 1 m is the flow rate divided by 1 m2.</p>
</html>"));
end parabolicFluxWeights;
