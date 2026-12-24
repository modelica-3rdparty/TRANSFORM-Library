within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses;
model ParabolicFluxLine "Geometry part of ParabolicFlux for one line of volumes"
  parameter Integer n(min=1)=1 "# of volumes";
  parameter Boolean exposeState_a=true "= true if the state of volume [1] is at face 1";
  parameter Boolean exposeState_b=false "= true if the state of volume [end] is at face [end]";
  final parameter Integer nFM=n + 1 - (if exposeState_a then 1 else 0) - (if exposeState_b then 1 else 0) "# of steps";
  input Boolean closedDim "= true if the line is closed on itself or runs from pole to pole of a sphere";
  input SI.Area faceAreas[n + 1] "Area of each volume face";
  input SI.Volume Vs[n] "Volumes";
  input SI.Length dlengths[n] "Length of each volume";
  final parameter Real G0[nFM,nFM](each unit="m", each fixed=false) "Matrix at the start";
  final parameter Boolean faceState(fixed=false) "= true if a state is on an end face with area and the line is not closed";
  Real scale[nFM](each unit="1") "Step resistances at the start divided by the current ones";
protected
  final parameter Boolean poles(fixed=false) "= true if the line runs from pole to pole: closed, but its end faces have no area";
  Boolean isClosed=closedDim and not poles and (exposeState_a <> exposeState_b) and n > 1;
  final parameter Integer iF=if exposeState_a then 1 else 0 "Face of step k is k + iF";
  Real Rv[n](each unit="1/m") "Resistance of each volume times conductivity, from its mean area";
  Real Ra[n + 1](each unit="1/m") "Part of a step before each face";
  Real Rb[n + 1](each unit="1/m") "Part of a step after each face";
  Real R[nFM](each unit="1/m") "Resistance of each step times conductivity";
  final parameter Real R0[nFM](each unit="1/m", each fixed=false) "R at the start";
initial equation
  // Compared with the largest volume of the line: the first one may be very thin
  poles = closedDim and faceAreas[1] < 1e-9*max(Vs[i]/dlengths[i] for i in 1:n);
  G0 = Functions.parabolicFluxMatrix(
    faceAreas,
    Vs,
    dlengths,
    exposeState_a,
    exposeState_b,
    isClosed,
    poles);
  R0 = R;
  faceState = (exposeState_a and faceAreas[1] > 1e-9*Vs[1]/dlengths[1] or exposeState_b and
    faceAreas[n + 1] > 1e-9*Vs[n]/dlengths[n]) and not closedDim;
equation
  for i in 1:n loop
    Rv[i] = dlengths[i]^2/Vs[i];
    Ra[i + 1] = (if i == 1 and exposeState_a and not isClosed and not poles then 1 else 0.5)*Rv[i];
    Rb[i] = (if i == n and exposeState_b and not isClosed and not poles then 1 else 0.5)*Rv[i];
  end for;
  Ra[1] = if isClosed then 0.5*Rv[n] else 0;
  Rb[n + 1] = if isClosed then 0.5*Rv[1] else 0;
  for k in 1:nFM loop
    R[k] = Ra[k + iF] + Rb[k + iF];
    scale[k] = R0[k]/R[k];
  end for;
  annotation (Documentation(info="<html>
<h4>Purpose</h4>
<p>The geometry part of <code>ParabolicFlux</code> and <code>ParabolicFluxMass</code> for one line, a row of <code>n</code> volumes along one dimension. It has no temperatures. The flow model that uses it combines its results with the conductivities and temperatures, or with the diffusion coefficients and concentrations of any number of substances:</p>
<pre>
Q[k] = sum(G0[k, j]*scale[j]*0.5*(lambda[j] + lambda[j + 1])*(T[j] - T[j + 1]) for j in 1:nFM)
</pre>
<p>Write it as one sum. If the product with the temperature difference is a variable of its own, a tool may solve an equation for it and divide by an element of <code>G0</code> that is zero.</p>
<h4>Results</h4>
<ul>
<li><code>G0[nFM,nFM]</code> [m]: matrix of the line at the start of the simulation, from <code>Functions.parabolicFluxMatrix</code>. It is found once.</li>
<li><code>scale[nFM]</code>: how the resistance of each step has changed since the start.</li>
<li><code>faceState</code>: true if, at the start, a state is at an end face that has area and the line is not closed. The flow models give a warning then.</li>
</ul>
<p><code>nFM</code>, the number of steps, is <code>n + 1</code> minus the number of exposed ends. If <code>closedDim</code> is true, exactly one end state is exposed and the line has at least two volumes, the line is closed: the step across the seam goes from the last volume to the first. If the end faces of such a line have no area, it runs from pole to pole of a sphere: no heat passes its ends, and all volumes have average temperatures.</p>
<h4>Geometry that changes in time</h4>
<p>The matrix is not found again. Row <code>k</code> of its inverse <code>M</code> is the temperature drop of step <code>k</code>, so it is scaled with the resistance of that step:</p>
<pre>
R[k]     = sum(c*dlengths[i]^2/Vs[i])     over the volumes i that the step passes
scale[k] = R0[k]/R[k]                     R0: value at the start
G        = G0*diagonal(scale)
</pre>
<p><code>dlengths/(Vs/dlengths)</code> is the length of a volume divided by its mean area. The factor <code>c</code> is 1/2 for a volume whose temperature is its average and 1 for an end volume whose state is at the face. A closed line passes half of the last and half of the first volume at the seam. A mean area is never zero, so this also works at the axis of a rod.</p>
<ul>
<li>Exact if the wall keeps its shape: all sizes change by the same factor, or a plane wall whose volumes keep their proportions.</li>
<li>Close if the radius ratio of the wall changes moderately.</li>
<li>Wrong, without a message, if the shape changes basically. A solid rod that gets a hole, for example, keeps the matrix of a rod with no flow across its axis.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li><code>exposeState_a</code>, <code>exposeState_b</code> and <code>closedDim</code> do not change in time.</li>
<li>The limits of the functions apply: positive volumes and lengths, no flow across an end face of exactly zero area, and a matrix that jumps between an inner radius of zero and a very small one.</li>
<li>The matrix is a parameter, so a tool that differentiates the flow rates needs no derivative of the functions, only that of <code>scale</code>.</li>
<li>A gradient of a result with respect to a dimension of the wall must include the start of the simulation, where <code>G0</code> and <code>R0</code> are found.</li>
</ul>
</html>"));
end ParabolicFluxLine;
