within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses;
model ParabolicFluxLine "Heat or tracer flow rates along one line of volumes, a parabola through three neighboring faces"
  parameter Integer n(min=1)=1 "# of volumes";
  parameter Integer nFM(min=1)=1 "# of flow models";
  parameter Boolean exposeState_a=true "= true if the state of volume [1] is at face 1";
  parameter Boolean exposeState_b=false "= true if the state of volume [end] is at face [end]";
  parameter Boolean fixedGeometry=true "= true if the geometry does not change in time: the matrix is found once at the start"
    annotation (Dialog(tab="Advanced"));
  parameter Boolean adiabatic=false "= true to turn off conduction along the line";
  input Boolean closedDim "= true if the line is closed on itself";
  input SI.Area faceAreas[n + 1] "Area of each volume face";
  input SI.Volume Vs[n] "Volumes";
  input SI.Length dlengths[n] "Length of each volume";
  input Real Ts[nFM + 1] "Temperature or concentration at the ends of each flow model";
  input Real lambdas[nFM + 1] "Thermal conductivity or diffusion coefficient at the ends of each flow model";
  output Real Q_flows[nFM] "Heat or molar flow rate of each flow model";
protected
  Boolean isClosed=closedDim and (exposeState_a <> exposeState_b) and n > 1;
  parameter Real G0[nFM,nFM](each unit="m", each fixed=false) "Matrix at the start";
  parameter SI.Area faceAreas0[n + 1](each fixed=false);
  parameter SI.Volume Vs0[n](each fixed=false);
  parameter SI.Length dlengths0[n](each fixed=false);
  Real G[nFM,nFM](each unit="m");
initial equation
  G0 = parabolicFluxMatrix(
    faceAreas,
    Vs,
    dlengths,
    nFM,
    exposeState_a,
    exposeState_b,
    isClosed);
  faceAreas0 = faceAreas;
  Vs0 = Vs;
  dlengths0 = dlengths;
equation
  if fixedGeometry then
    G = G0;
    assert(noEvent(sum(abs(faceAreas[i] - faceAreas0[i]) for i in 1:n + 1) <= 1e-6*sum(faceAreas0) and sum(abs(Vs[i] - Vs0[i]) for i in 1:n) <= 1e-6*sum(Vs0)
      and sum(abs(dlengths[i] - dlengths0[i]) for i in 1:n) <= 1e-6*sum(dlengths0)),
      "ParabolicFlux: the geometry changes in time; set fixedGeometry = false");
  else
    G = parabolicFluxMatrix(
      faceAreas,
      Vs,
      dlengths,
      nFM,
      exposeState_a,
      exposeState_b,
      isClosed);
  end if;
  for k in 1:nFM loop
    Q_flows[k] = if adiabatic then 0 else sum(G[k, j]*0.5*(lambdas[j] + lambdas[j + 1])*(Ts[j] - Ts[j + 1]) for j in 1:nFM);
  end for;
  annotation (Documentation(info="<html>
<p>The temperature of a volume is its average, except that of an end volume with an exposed state, which is at the face. A step between two volumes uses flow rates at inner faces only.</p>
</html>"));
end ParabolicFluxLine;
