within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.FourQuadrant;
package Monitoring
  "Optional monitoring of the inlet of Pump_FourQuadrant (by default nothing is computed)"
  extends Modelica.Icons.Package;

  model Base "No monitoring, any medium (default)"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium
      "Medium at the pump inlet";
    input Medium.ThermodynamicState state_in "Inlet state (port_a, inStream)";
    annotation (Documentation(info="<html>
<p>No monitoring; the base of every monitoring model, with the pump's inlet state as input.</p>
</html>"));
  end Base;

  model NPSH
    "Net positive suction head available at port_a; needs a medium with a saturation pressure"
    // The narrowing is here, not on the pump, so that the pump takes any medium (as
    // Modelica.Fluid.Machines.BaseClasses.PumpMonitoring.PumpMonitoringNPSH). Selecting this model
    // with a medium that has no saturationPressure is a translation error that names the medium.
    extends Base(redeclare replaceable package Medium =
          Modelica.Media.Interfaces.PartialTwoPhaseMedium);
    SI.Pressure p_vapor "Saturation pressure at the inlet temperature";
    SI.Length NPSHa "Net positive suction head available at port_a (output only, no assert)";
  equation
    p_vapor = Medium.saturationPressure(Medium.temperature(state_in));
    NPSHa = (Medium.pressure(state_in) - p_vapor)/(Medium.density(state_in)*Modelica.Constants.g_n);
    annotation (Documentation(info="<html>
<p>The net positive suction head available at the pump inlet,
NPSHa = (p - p_vapor(T))/(d*g_n), from the inlet state. An output only: it does not change the pump
and asserts nothing. Needs a medium with a saturation pressure (a two-phase medium).</p>
</html>"));
  end NPSH;

  annotation (Documentation(info="<html>
<p>Models for the <code>Monitoring</code> slot of <code>Pump_FourQuadrant</code>: values computed from
the inlet state for the user to read. They do not change the pump.</p>
</html>"));
end Monitoring;
