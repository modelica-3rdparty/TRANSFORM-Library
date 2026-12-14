within TRANSFORM.Examples;
package SodiumFastReactor "A general implementation of a sodium fast nuclear reactor"
  extends TRANSFORM.Icons.ExamplesPackage;
  annotation (Documentation(info="<html>
<p>Run <code>SFR</code>: a sodium-cooled reactor with two core zones, reflector and shield, three intermediate loops and three decay heat removal loops. Both kinds of loop give their heat to air and are in <code>Components</code>.</p>
<p>Simplifications: the pumps give a set mass flow rate. The fuel and coolant temperature feedback on reactivity is set to zero, so the power does not react to temperature. There is no steam cycle, and the control system is empty.</p>
</html>"));
end SodiumFastReactor;
