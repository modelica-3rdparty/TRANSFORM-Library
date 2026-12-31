within TRANSFORM.Media.Interfaces.Solids;
partial package PartialSimpleAlloy "Material properties based on tables"
  extends TRANSFORM.Media.Interfaces.Solids.PartialAlloy(Temperature(min=T_min,
        max=T_max),T_density=0.5*(T_min+T_max),
        T_lowest=T_min, T_highest=T_max);
  // Constants to be set in actual Medium
  constant Modelica.Units.SI.Temperature T_min
    "Minimum temperature valid for medium model";
  constant Modelica.Units.SI.Temperature T_max
    "Maximum temperature valid for medium model";
  constant SI.MolarMass MM_const=0.1 "Molar mass";

  redeclare record extends ThermodynamicState "Thermodynamic state"
    Temperature T "Temperature";
  end ThermodynamicState;

  redeclare replaceable model extends BaseProperties(T(stateSelect=if preferredMediumStates
           then StateSelect.prefer else StateSelect.default))
    "Base properties of T dependent medium"
    Boolean above[size(Ts_event, 1)]={T > Ts_event[i] for i in 1:size(Ts_event, 1)}
      "= true above each temperature of Ts_event";
  equation
    assert(T >= T_min and T <= T_max, "Temperature T (= " + String(T) +
      " K) is not in the allowed range (" + String(T_min) + " K <= T <= " +
      String(T_max) + " K) required from medium model \"" + mediumName + "\".");
    state.T = T;
    d = density(state);
    h = specificEnthalpy(state);
    u = h;
    MM = MM_const;
  end BaseProperties;

  redeclare replaceable function extends setState_T
    "Returns state record, given temperature"
  algorithm
    state := ThermodynamicState(T=T);
    // Inline=true: without it OpenModelica 1.27.1 writes "$cse.T = setState_T(T)" (a record
    // into a Real) when T is fixed, and its generated C does not compile. Dymola is unaffected.
    annotation (Inline=true, smoothOrder=3);
  end setState_T;

  redeclare replaceable function extends setSmoothState
    "Return thermodynamic state so that it smoothly approximates: if x > 0 then state_a else state_b"
  algorithm
    state := ThermodynamicState(T=Modelica.Media.Common.smoothStep(
        x,
        state_a.T,
        state_b.T,
        x_small));
    annotation (Inline=true, smoothOrder=3);
  end setSmoothState;

  redeclare replaceable function extends temperature
    "Return temperature as a function of the thermodynamic state record"
  algorithm
    T := state.T;
    annotation (Inline=true, smoothOrder=2);
  end temperature;

  redeclare replaceable function extends specificInternalEnergy
    "Return specific internal energy as a function of the thermodynamic state record"
  algorithm
    u := specificEnthalpy(state);
    annotation (Inline=true, smoothOrder=2);
  end specificInternalEnergy;

  redeclare replaceable function extends molarMass "Molar mass"
  algorithm
    MM := MM_const;
    annotation (Inline=true, smoothOrder=2);
  end molarMass;
  annotation (Documentation(info="<html>
<p>Base of a solid material whose properties depend only on the temperature. To make a material, extend it and give</p>
<ul>
<li><code>mediumName</code>, <code>T_min</code> and <code>T_max</code>: a model that uses <code>BaseProperties</code> stops with a message when the temperature leaves this range, and the finite-difference cylinder gives a warning;</li>
<li>the functions <code>density</code>, <code>specificHeatCapacityCp</code>, <code>specificEnthalpy</code> and <code>thermalConductivity</code> of <code>state.T</code>, written as <code>redeclare replaceable function extends</code>.</li>
</ul>
<p>The enthalpy is the integral of the heat capacity from <code>T_reference</code> (25 &deg;C) plus <code>h_reference</code> (0). The internal energy is equal to the enthalpy.</p>
<p>To change one property of a material, extend the material and give the function anew, in full:</p>
<pre>package IrradiatedUO2
  extends TRANSFORM.Media.Solids.UO2(mediumName=\"IrradiatedUO2\");
  redeclare function thermalConductivity
    extends Modelica.Icons.Function;
    input ThermodynamicState state;
    output ThermalConductivity lambda;
  algorithm
    lambda := 1/(0.12 + 2.5e-4*state.T);
    annotation (Inline=true, smoothOrder=2);
  end thermalConductivity;
end IrradiatedUO2;</pre>
<p>With another heat capacity give the enthalpy that belongs to it too.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The molar mass is 0.1 kg/mol unless the material sets <code>MM_const</code>.</li>
<li><code>use_constantDensity = true</code> asks for the density at <code>T_density</code>, by default the middle of the range. It acts only if the function <code>density</code> of the material reads it.</li>
<li><a href=\"modelica://TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy_TableBased\">PartialSimpleAlloy_TableBased</a> and <a href=\"modelica://TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy_SplineBased\">PartialSimpleAlloy_SplineBased</a> take tables instead of functions.</li>
</ul>
</html>"));
end PartialSimpleAlloy;
