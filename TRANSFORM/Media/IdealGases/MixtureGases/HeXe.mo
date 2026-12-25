within TRANSFORM.Media.IdealGases.MixtureGases;
package HeXe "Helium xenon mixture (Change reference_X to customize)"
  //To get a known molar mass (MM_X) here is how to set X (X is the He fraction, 1-X is the Xe fraction):
  //X = MM_He/MM_X * (MM_Xe-MM_X)/(MM_Xe-MM_He)
  //Ex. MM_X = 15 gm/mol, X = 0.2437862
  extends Modelica.Media.IdealGases.Common.MixtureGasNasa(
    mediumName="HeliumXenon",
    data={Modelica.Media.IdealGases.Common.SingleGasesData.He,Modelica.Media.IdealGases.Common.SingleGasesData.Xe},
    fluidConstants={Modelica.Media.IdealGases.Common.FluidData.He,TRANSFORM.Media.IdealGases.Common.FluidData.Xe},
    substanceNames={"Helium","Xenon"},
    reference_X={0.5,0.5},
    fixedX=true);

  redeclare replaceable function thermalConductivity "Thermal conductivity of the mixture"
    extends Modelica.Icons.Function;
    input ThermodynamicState state "Thermodynamic state record";
    input Integer method=methodForThermalConductivity "Not used, kept for calls that name it";
    output ThermalConductivity lambda "Thermal conductivity";
  algorithm
    lambda := TRANSFORM.Media.IdealGases.Common.Functions.thermalConductivity_HeXe(state.T, state.X[1]/data[1].MM/(state.X[1]/data[1].MM + state.X[2]/data[2].MM));
    annotation (smoothOrder=2);
  end thermalConductivity;

  annotation (Documentation(info="<html>
<p>Mixture of helium and xenon as ideal gases with a composition set by <code>reference_X</code>, or free with <code>fixedX=false</code>.</p>
<h4>Assumptions and limits</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Range</th><th>Source</th></tr>
<tr><td>Thermal conductivity</td><td>300 to 1300 K, within 5 %, the pure gases within 7 %</td><td><code>TRANSFORM.Media.IdealGases.Common.Functions.thermalConductivity_HeXe</code></td></tr>
<tr><td>Viscosity</td><td>400 to 1200 K, within 5 % for mixtures of 20 to 84 g/mol</td><td><code>Modelica.Media.IdealGases</code>, compared with [Johnson2006]</td></tr>
</table>
<h4>References</h4>
<p>[Johnson2006] Johnson, P. K. <i>A Method for Calculating Viscosity and Thermal Conductivity of a Helium-Xenon Gas Mixture</i>. NASA/CR-2006-214394, 2006.</p>
</html>"));
end HeXe;
