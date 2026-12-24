within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Functions;
function parabolicFluxMatrix "Matrix G of a line of volumes: the flow rates are G*(conductivity*temperature difference) over its steps"
  extends Modelica.Icons.Function;
  input SI.Area faceAreas[:] "Area of each volume face";
  input SI.Volume Vs[size(faceAreas, 1) - 1] "Volumes";
  input SI.Length dlengths[size(faceAreas, 1) - 1] "Length of each volume";
  input Boolean exposeState_a "= true if the state of volume [1] is at face 1";
  input Boolean exposeState_b "= true if the state of volume [end] is at face [end]";
  input Boolean isClosed "= true if the line is closed on itself";
  input Boolean poles=false "= true if the line runs from pole to pole of a sphere: no flow crosses its ends and all states are averages";
  output Real G[size(faceAreas, 1) - (if exposeState_a then 1 else 0) - (if exposeState_b then 1 else 0),size(faceAreas, 1) - (if exposeState_a then 1 else 0) - (if exposeState_b then 1 else 0)](each unit="m")
    "Conductance per conductivity";
protected
  Integer n=size(Vs, 1) "# of volumes";
  Integer nFM=size(G, 1) "# of steps";
  SI.Volume vf[size(faceAreas, 1)] "Volume below each face";
  Real J[size(Vs, 1),4](each unit="1/m") "Moments of each volume";
  Real M[size(G, 1),size(G, 1)](each unit="1/m") "Conductivity*temperature difference per flow rate";
  Integer iF=if exposeState_a then 1 else 0 "Face of step k is k + iF";
  Real w[size(faceAreas, 1)](each unit="1/m") "Row of M for a line from pole to pole, by face";
algorithm
  for i in 1:n loop
    assert(Vs[i] > 0 and dlengths[i] > 0,
      "The volumes (Vs) and lengths (dlengths) of a line of volumes must be positive. ParabolicFlux and ParabolicFluxMass need the shape of the volumes: give faceAreas, dlengths and Vs.");
    // The bound allows for rounding of a face area that should be zero
    assert(min(faceAreas[i], faceAreas[i + 1]) > -1e-9*Vs[i]/dlengths[i],
      "The face areas (faceAreas) of a line of volumes must not be negative. ParabolicFlux and ParabolicFluxMass need the shape of the volumes: give faceAreas, dlengths and Vs.");
  end for;
  vf[1] := 0;
  for i in 1:n loop
    vf[i + 1] := vf[i] + Vs[i];
    J[i, :] := fluxMoments(
      faceAreas[i],
      faceAreas[i + 1],
      Vs[i],
      dlengths[i]);
  end for;
  for k in 1:nFM loop
    if poles and (k + iF == 1 or k + iF == n + 1) then
      // Practically no flow, but a port that nothing is connected to still gets a temperature
      M[k, :] := zeros(nFM);
      M[k, k] := 1e12*dlengths[if k + iF == 1 then 1 else n]^2/Vs[if k + iF == 1 then 1 else n];
    elseif poles then
      // No flow at either pole: both are points of the parabola with the same flow, as the seam of a ring is
      w[1] := 0;
      w[2:n + 1] := parabolicFluxWeights(
        vf,
        J,
        k + iF,
        true,
        false,
        true,
        true,
        true);
      M[k, :] := w[1 + iF:nFM + iF];
    else
      M[k, :] := parabolicFluxWeights(
        vf,
        J,
        k + iF,
        exposeState_a,
        exposeState_b,
        isClosed,
        faceAreas[1] <= 1e-9*Vs[1]/dlengths[1],
        faceAreas[n + 1] <= 1e-9*Vs[n]/dlengths[n]);
    end if;
  end for;
  G := Modelica.Math.Matrices.inv(M);
  annotation (Inline=false, Documentation(info="<html>
<h4>Purpose</h4>
<p>Heat flow rates of all steps of a line of volumes from the temperature differences over the steps:</p>
<pre>
Q[k] = sum(G[k, j]*lambda[j]*(T[j] - T[j + 1]) for j in 1:nFM)
</pre>
<p><code>T[1]</code> to <code>T[nFM + 1]</code> are the temperatures in order along the line: the port, if the end state is not exposed, then the volumes, then the other port. <code>lambda[j]</code> is the conductivity of step <code>j</code>. The matrix depends on the geometry only. The same matrix serves a substance, with its diffusion coefficient and concentrations.</p>
<h4>Arguments and result</h4>
<ul>
<li><code>faceAreas[n + 1]</code> [m2], <code>Vs[n]</code> [m3], <code>dlengths[n]</code> [m]: areas of the faces, volumes, and lengths of the volumes along the line.</li>
<li><code>exposeState_a</code>, <code>exposeState_b</code>, <code>isClosed</code>: as in <code>parabolicFluxWeights</code>.</li>
<li><code>poles</code>: true for a line from pole to pole of a sphere. Then practically no flow crosses its ends, whatever is connected there, and the exposed states are averages like the others. The rows of the inner steps are those of a closed line, with no flow at its seam.</li>
<li><code>G[nFM,nFM]</code> [m]: conductance per conductivity.</li>
</ul>
<p>Step <code>k</code> crosses face <code>k</code>, or face <code>k + 1</code> if <code>exposeState_a</code> is true:</p>
<table border=1 cellspacing=0 cellpadding=2>
<tr><th>exposeState_a</th><th>exposeState_b</th><th>nFM</th><th>faces crossed</th></tr>
<tr><td>false</td><td>false</td><td>n + 1</td><td>1 to n + 1</td></tr>
<tr><td>true</td><td>false</td><td>n</td><td>2 to n + 1</td></tr>
<tr><td>false</td><td>true</td><td>n</td><td>1 to n</td></tr>
<tr><td>true</td><td>true</td><td>n - 1</td><td>2 to n</td></tr>
</table>
<h4>Method</h4>
<ol>
<li><code>fluxMoments</code> gives the integrals of each volume.</li>
<li><code>parabolicFluxWeights</code> gives row <code>k</code> of <code>M</code> [1/m]: <code>lambda[k]*(T[k] - T[k + 1]) = M[k, :]*Q</code>.</li>
<li><code>G</code> is the inverse of <code>M</code>.</li>
</ol>
<p>The flow rates along the line are solved together in here, so a tool has no equation system to solve in each step.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The run stops if a volume or a length is not positive or a face area is negative (with a message, or with a division by zero for a volume of exactly zero), and if <code>M</code> has no inverse.</li>
<li>An end face with an area of zero (less than 1e-9 of the mean area of its volume), such as the axis of a solid rod, is treated as a face that no heat crosses. Any larger area is not, however small it is. So <code>G</code> jumps between an inner radius of zero and a very small one. Use exactly 0 for a solid rod.</li>
<li>The cost of the inverse grows with the cube of <code>nFM</code>. <code>ParabolicFluxLine</code> pays it once, at the start.</li>
<li>The function has no derivative. None is needed where <code>G</code> is a parameter, as in <code>ParabolicFluxLine</code>: the flow rates are then linear in the temperature differences.</li>
</ul>
<h4>Example</h4>
<p>Three plane volumes of 1 m2 and 1 m, no exposed state, <code>nFM = 4</code>:</p>
<pre>
            | 7/24  6/24 -1/24   0   |            | 24/7 -6/7  1/7   0   |
M (1/m)  =  |  0     1     0     0   |  G (m)  =  |  0    1    0     0   |
            |  0     0     1     0   |            |  0    0    1     0   |
            |  0   -1/24  6/24  7/24 |            |  0    1/7 -6/7  24/7 |
</pre>
<p>With 1 W through all faces the products of conductivity and temperature difference are 1/2, 1, 1, 1/2 W/m (half a volume, two whole steps, half a volume). Check of row 1: <code>24/7*1/2 - 6/7*1 + 1/7*1 = 1</code>.</p>
</html>"));
end parabolicFluxMatrix;
