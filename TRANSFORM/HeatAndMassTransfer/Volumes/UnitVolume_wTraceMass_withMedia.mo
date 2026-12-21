within TRANSFORM.HeatAndMassTransfer.Volumes;
model UnitVolume_wTraceMass_withMedia "Lumped solid volume model with trace substances"
  extends Volumes.UnitVolume_withMedia;
  import Modelica.Fluid.Types.Dynamics;
  parameter Integer nC=1 "# of substances";
  parameter Dynamics traceDynamics=Dynamics.DynamicFreeInitial
    "Formulation of trace substance balances"
    annotation (Dialog(tab="Initialization", group="Dynamics"));
  parameter SI.Concentration C_start[nC]=zeros(nC) "Start concentration" annotation (Dialog(
        tab="Initialization", group="Start Value: Trace Substance"));
  input SI.MolarFlowRate nC_gen[nC]=zeros(nC) "Molar generation rate in one parallel component"
    annotation (Dialog(group="Inputs"));
  parameter SItf.NonDim C_nominal[nC] = fill(1e-6,nC) "Nominal concentration that scales nCs_scaled [mol/m3]" annotation(Dialog(tab="Advanced"));
  SItf.Mole nCs[nC] "Trace substance moles";
  SItf.Mole[nC] nCs_scaled "Trace substance moles divided by C_nominal";
  SI.Concentration C[nC](each stateSelect=(if traceDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer), start=C_start)
    "Trace substance concentration";
  Interfaces.MolePort_State portM(nC=nC) "Trace substance port of the volume"
    annotation (Placement(transformation(extent={{30,-110},{50,-90}}),
        iconTransformation(extent={{30,-110},{50,-90}})));
initial equation
  if traceDynamics == Dynamics.SteadyStateInitial then
    der(nCs) = zeros(nC);
  elseif traceDynamics == Dynamics.FixedInitial then
    C = C_start;
  end if;
equation
  // Total Quantities
  nCs = V.*C;
  // Trace Balance
  if traceDynamics == Dynamics.SteadyState then
    zeros(nC) = portM.n_flow/nParallel + nC_gen;
    nCs = nCs_scaled.*C_nominal;
  else
    der(nCs_scaled)  = (portM.n_flow/nParallel + nC_gen)./C_nominal;
    nCs = nCs_scaled.*C_nominal;
  end if;
  // Port Definitions
  portM.C = C;
  annotation (defaultComponentName="volume",
Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end UnitVolume_wTraceMass_withMedia;
