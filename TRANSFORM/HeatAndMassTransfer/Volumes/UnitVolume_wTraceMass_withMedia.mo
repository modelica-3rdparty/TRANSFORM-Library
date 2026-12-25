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
  // Either C or nCs_scaled can become the state, so both have the start value
  SItf.Mole[nC] nCs_scaled(start=C_start*V_start ./ C_nominal) "Trace substance moles divided by C_nominal";
  SI.Concentration C[nC](each stateSelect=(if traceDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer), start=C_start)
    "Trace substance concentration";
  Interfaces.MolePort_State portM(nC=nC) "Trace substance port of the volume"
    annotation (Placement(transformation(extent={{30,-110},{50,-90}}),
        iconTransformation(extent={{30,-110},{50,-90}})));
protected
  final parameter SI.Volume V_start(fixed=false) "Volume at the start";
initial equation
  V_start = V;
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
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p><code>UnitVolume_withMedia</code> with trace substances: solid volume with one temperature and one concentration for each substance, a heat port and a mass port. The properties of the solid come from a material package.</p>
<h4>Equations</h4>
<pre>V*der(C) = portM.n_flow/nParallel + nC_gen      for a constant volume</pre>
<h4>Use</h4>
<ul>
<li>The mass port is at the concentration of the volume, without the diffusion resistance between its center and its surface: put that resistance next to it, for example <code>Resistances.Mass.Plane</code>.</li>
<li>Concentrations are in mol per m3 of the solid. Where the concentration jumps at the surface, as between a metal and a liquid, put a <code>SolubilityInterface</code> there.</li>
<li>Decay and other losses are not included: give them as a negative <code>nC_gen</code>.</li>
</ul>
</html>"));
end UnitVolume_wTraceMass_withMedia;
