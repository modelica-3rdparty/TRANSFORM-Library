within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase;
package LaminarTurbulent_ReynoldsRelation "Wall friction and form loss | fL/D + K = A + B*Re^(-C)"
  annotation (Documentation(info="<html>
<p>Wall friction from a Reynolds relation of the loss coefficient, fL/D+K = A + B&middot;Re<sup>-C</sup>, so that dp = (A&middot;Re<sup>2</sup> + B&middot;Re<sup>2-C</sup>)&middot;&mu;<sup>2</sup>/(2&middot;&rho;&middot;D<sup>2</sup>) with the upstream density and viscosity. A, B and C hold for the whole flow path of one call, length included; for example A = 0, B = 64&middot;L/D and C = 1 is laminar flow in a straight pipe of length L. Function dp_DP() gives the pressure drop from the mass flow rate and dp_MFLOW() the mass flow rate from the pressure drop; the two are exact inverses of each other for A &ge; 0, B &ge; 0, A + B &gt; 0 and C &lt; 2, the range in which the pressure drop rises monotonically with the flow. </p>
<p>Additionally to wall friction, this component properly implements static head. With respect to the latter, two cases can be distinguished. In the case shown next, the change of elevation with the path from a to b has the opposite sign of the change of density. </p>
<p><img src=\"modelica://Modelica/Resources/Images/Fluid/Components/PipeFrictionStaticHead_case-a.png\" alt=\"PipeFrictionStaticHead_case-a.png\"/> </p>
<p>In the case illustrated second, the change of elevation with the path from a to b has the same sign of the change of density. </p>
<p><img src=\"modelica://Modelica/Resources/Images/Fluid/Components/PipeFrictionStaticHead_case-b.png\" alt=\"PipeFrictionStaticHead_case-b.png\"/> </p>
</html>"));
end LaminarTurbulent_ReynoldsRelation;
