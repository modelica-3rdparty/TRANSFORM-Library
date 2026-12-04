within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.FourQuadrant;
package Degradation
  "Slot of Pump_FourQuadrant for head and torque degradation (cavitation, two-phase inlet)"
  extends Modelica.Icons.Package;

  partial model PartialSlot
    "Interface for any medium: single-phase relative head h1 and torque beta1 in, degraded h and beta out"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium
      "Medium at the pump inlet";
    input Medium.ThermodynamicState state_in "Inlet state (port_a, inStream)";
    input Real v "Relative flow V_flow/V_flow_nominal";
    input Real alpha "Relative speed omega/omega_nominal";
    input Real h1 "Single-phase relative head";
    input Real beta1 "Single-phase relative hydraulic torque";
    output Real h "Relative head used by the pump";
    output Real beta "Relative hydraulic torque used by the pump";
    annotation (Documentation(info="<html>
<p>Interface of a degradation model. The pump passes the inlet state, its relative flow and speed and
the single-phase relative head <code>h1</code> and torque <code>beta1</code> from its map; the model
returns the relative head <code>h</code> and torque <code>beta</code> the pump uses. A model that needs
properties only some media have (a saturation pressure, a void fraction) narrows its own
<code>Medium</code>, so that the pump itself takes any medium.</p>
</html>"));
  end PartialSlot;

  model Identity "No degradation, any medium: h = h1, beta = beta1 (default)"
    extends PartialSlot;
  equation
    h = h1;
    beta = beta1;
    annotation (Documentation(info="<html>
<p>No degradation: the pump uses its single-phase map as it is.</p>
</html>"));
  end Identity;

  annotation (Documentation(info="<html>
<p>Models for the <code>Degradation</code> slot of <code>Pump_FourQuadrant</code>, which changes the
map's head and torque, for example for cavitation or a two-phase inlet. Only <code>Identity</code>
(no degradation) is provided; a model of your own extends <code>PartialSlot</code>.</p>
</html>"));
end Degradation;
