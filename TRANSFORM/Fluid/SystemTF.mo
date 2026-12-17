within TRANSFORM.Fluid;
model SystemTF
  "Fluid system properties and default values (ambient, flow direction, initialization)"
  import TRANSFORM.Types.Dynamics;
  replaceable package Medium = Modelica.Media.Water.StandardWater
    constrainedby Modelica.Media.Interfaces.PartialMedium "Medium properties"
    annotation (choicesAllMatching=true);
  parameter Modelica.Units.SI.AbsolutePressure p_ambient=101325
    "Default ambient pressure" annotation (Dialog(group="Environment"));
  parameter Modelica.Units.SI.Temperature T_ambient=293.15
    "Default ambient temperature" annotation (Dialog(group="Environment"));
  parameter Modelica.Units.SI.Acceleration g_n_start=g
    "Gravitational acceleration at the start; set this one for a constant gravity" annotation (Dialog(group="Environment"));
  input Modelica.Units.SI.Acceleration g_n=g_n_start
    "Gravitational acceleration during the run; may change in time" annotation (Dialog(group="Environment"));
  // Old name of g_n_start, kept working for one release (conversion rule in ConvertTRANSFORM_from_1.3.0.mos); goes in 1.5.0.
  parameter Modelica.Units.SI.Acceleration g=Modelica.Constants.g_n
    "Deprecated, removed in 1.5.0: use g_n_start" annotation (Dialog(tab="Advanced", group="Deprecated"));
  parameter Boolean allowFlowReversal = true
    "= true to allow flow reversal, false restricts to design direction (port_a -> port_b)"
    annotation(Dialog(tab="Advanced"), Evaluate=true);
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics massDynamics=energyDynamics "Formulation of mass balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics substanceDynamics=massDynamics
    "Formulation of substance balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics traceDynamics=massDynamics
    "Formulation of trace substance balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics momentumDynamics=Dynamics.SteadyState
    "Formulation of momentum balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter SI.AbsolutePressure p_start=Medium.p_default "Pressure" annotation (
     Dialog(tab="Initialization", group="Start Value: Absolute Pressure"));
  parameter Boolean use_T_start=true "Use T_start if true, otherwise h_start"
    annotation (Evaluate=true, Dialog(tab="Initialization", group="Start Value: Temperature"));
  parameter SI.Temperature T_start=Medium.T_default "Temperature" annotation (
      Evaluate=true, Dialog(
      tab="Initialization",
      group="Start Value: Temperature",
      enable=use_T_start));
  parameter SI.SpecificEnthalpy h_start=Medium.specificEnthalpy_pTX(
      p_start,
      T_start,
      X_start) "Specific enthalpy" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_T_start));
  parameter SI.MassFraction X_start[Medium.nX]=Medium.X_default "Mass fraction"
    annotation (Dialog(
      tab="Initialization",
      group="Start Value: Species Mass Fraction",
      enable=Medium.nXi > 0));
  parameter SItf.ExtraProperty C_start[Medium.nC]=fill(0, Medium.nC)
    "Mass-Specific value" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Trace Substances",
      enable=Medium.nC > 0));
  parameter SI.MassFlowRate m_flow_start = 0 "Mass flow rate"
    annotation (Dialog(tab="Initialization", group="Start Value: Mass Flow Rate"));
  // Visualization
  parameter Boolean showName = true "= true to show the component name on the icon" annotation(Dialog(tab="Visualization"));
  parameter Boolean showDesignFlowDirection = true annotation(Dialog(tab="Visualization"));
  parameter Boolean showColors = false "Toggle dynamic color display"  annotation(Dialog(tab="Visualization",group="Color Coding"));
  input Real val_min = 293.15 "val <= val_min is mapped to colorMap[1,:]" annotation(Dialog(tab="Visualization",group="Color Coding",enable=showColors));
  input Real val_max = 373.15
                             "val >= val_max is mapped to colorMap[end,:]" annotation(Dialog(tab="Visualization",group="Color Coding",enable=showColors));
  annotation (
    defaultComponentName="systemTF",
    defaultComponentPrefixes="inner",
    missingInnerMessage="
Your model is using an outer \"systemTF\" component but
an inner \"systemTF\" component is not defined.
For simulation drag TRANSFORM.Fluid.SystemTF into your model
to specify system properties.",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,
            100}}), graphics={
        Text(
          extent={{-150,150},{150,110}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName)),
          Ellipse(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillPattern=FillPattern.Solid,
          fillColor={226,226,226})}),
    Documentation(info="<html>
<p>Settings shared by a whole model. Place one, with the name <code>systemTF</code> and the prefix <code>inner</code>, in the top-level model.</p>
<h4>Settings the components follow</h4>
<ul>
<li>Gravity: <code>g_n_start</code> and <code>g_n</code>. Set <code>g_n_start</code> for a constant gravity; it also enters the start pressures of the tanks. Set <code>g_n</code> as well if gravity changes in time. The pipes, volumes, tanks and fittings whose pressures depend on a height or a level take <code>g_n</code> as the default of their own <code>g_n</code>, so a single component can still have another value. <code>BoilerDrum</code> and <code>Deaerator</code> also keep a <code>g_n_start</code> of their own during the run.</li>
<li>Colors: <code>showColors</code>, <code>val_min</code> and <code>val_max</code>, for the pipes, volumes and heat exchangers whose icon can show a color.</li>
</ul>
<h4>Settings for convenience</h4>
<p>All other settings (the ambient conditions, flow reversal, dynamics, start values, and the display of names and flow directions) do nothing on their own. Assign them to the components that should share them, for example <code>energyDynamics=systemTF.energyDynamics</code>: one change here then reaches all of them.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Place it only at the top level. A subsystem that has its own <code>systemTF</code> uses that one, without a message, and no longer follows the top level.</li>
<li>Without a <code>systemTF</code> the tool adds one with the default values and reports it.</li>
<li>Pumps keep the standard gravity of the earth, because their head curves are given in meters at that gravity.</li>
<li>The boiling, condensation and bubble rise correlations keep the standard gravity of the earth.</li>
</ul>
</html>"));
end SystemTF;
