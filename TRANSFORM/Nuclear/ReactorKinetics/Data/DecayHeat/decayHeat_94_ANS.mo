within TRANSFORM.Nuclear.ReactorKinetics.Data.DecayHeat;
record decayHeat_94_ANS
  "94 groups | Standard ANSI/ANS-5.1, weighted by the shares of U-235, U-238, Pu-239 and Pu-241"
  extends PartialDecayHeat_powerBased(
    extraPropertiesNames=TRANSFORM.Utilities.Strings.fillNumString(94, "DHGroup"),
    C_nominal=fill(1e14, nC),
    lambdas=cat(1, lambdas_f[1, :], lambdas_f[2, :], lambdas_f[3, :], lambdas_f[4, :], lambdas_c),
    efs=cat(1,
        shares[1]*alphas_f[1, :] ./ lambdas_f[1, :],
        shares[2]*alphas_f[2, :] ./ lambdas_f[2, :],
        shares[3]*alphas_f[3, :] ./ lambdas_f[3, :],
        shares[4]*alphas_f[4, :] ./ lambdas_f[4, :],
        captures*{ws_c[1] - ws_c[2]*lambdas_c[2]/(lambdas_c[1] - lambdas_c[2]),
          ws_c[2]*lambdas_c[1]/(lambdas_c[1] - lambdas_c[2])})*MeV/w_f);
  parameter SItf.NonDim fissions[4]={1,0,0,0}
    "Share of the fissions in U-235, U-238 (fast), Pu-239 and Pu-241; only their ratios count";
  parameter SItf.NonDim captures(min=0)=0 "Neutrons captured in U-238 per fission, for U-239 and Np-239";
  final parameter SItf.NonDim shares[4]=TRANSFORM.Nuclear.ReactorKinetics.Functions.normalizedShares(fissions)
    "Shares of the fissions, with the sum 1";
  parameter SI.Energy ws_total[4]=MeV*{202.2,205.5,211.2,213.7}
    "Energy of a fission with the decay heat of its products, order as in fissions";
  final parameter SI.Energy w_f=sum(shares[i]*(ws_total[i] - MeV*sum(alphas_f[i, :] ./ lambdas_f[i, :])) for i in 1:4)
    "Mean energy of a fission without the decay heat";
  final constant Real MeV(unit="J/MeV")=1.602176634e-13;
  // Heat t seconds after a fission: sum(alphas_f*exp(-lambdas_f*t))
  final constant Real alphas_f[4,23](each unit="MeV/s")=[
    0.65057,0.51264,0.24384,0.1385,0.05544,0.022225,0.0033088,0.00093015,0.00080943,0.00019567,
    3.2535e-5,7.5595e-6,2.5232e-6,4.9948e-7,1.8531e-7,2.6608e-8,2.2398e-9,8.1641e-12,8.7797e-11,
    2.5131e-14,3.2176e-16,4.5038e-17,7.4791e-17;
    1.2311,1.1486,0.70701,0.25209,0.07187,0.028291,0.0068382,0.0012322,0.00068409,0.00016975,2.4182e-5,
    6.6356e-6,1.0075e-6,4.9894e-7,1.6352e-7,2.3355e-8,2.8094e-9,3.6236e-11,6.4577e-11,4.4963e-14,
    3.6654e-16,5.6293e-17,7.1602e-17;
    0.2083,0.3853,0.2213,0.0946,0.03531,0.02292,0.003946,0.001317,0.0007052,0.0001432,1.765e-5,7.347e-6,
    1.747e-6,5.481e-7,1.671e-7,2.112e-8,2.996e-9,5.107e-11,5.73e-11,4.138e-14,1.088e-15,2.454e-17,
    7.557e-17;
    0.69719,0.49499,0.14422,0.062519,0.029637,0.0049236,0.00070004,0.0012989,-0.0002354,0.00058466,
    6.5066e-5,-5.184e-5,5.6861e-5,1.8962e-6,4.4108e-7,1.646e-7,4.2263e-10,1.6772e-8,-4.632e-10,
    3.8784e-9,1.0481e-10,-1.791e-12,5.2476e-11]
    "Decay heat of each term right after a fission";
  final constant SItf.InverseTime lambdas_f[4,23]=[
    22.138,0.51587,0.19594,0.10314,0.033656,0.011681,0.003587,0.001393,0.0006263,0.00018906,5.4988e-5,
    2.0958e-5,1.001e-5,2.5438e-6,6.6361e-7,1.229e-7,2.7213e-8,4.3714e-9,7.578e-10,2.4786e-10,2.2384e-13,
    2.46e-14,1.5699e-14;
    3.2881,0.93805,0.37073,0.11118,0.036143,0.013272,0.0050133,0.0013655,0.00055158,0.00017873,
    4.9032e-5,1.7058e-5,7.0465e-6,2.319e-6,6.448e-7,1.2649e-7,2.5548e-8,8.4782e-9,7.513e-10,2.4188e-10,
    2.2739e-13,9.0536e-14,5.6098e-15;
    10.02,0.6433,0.2186,0.1004,0.03728,0.01435,0.004549,0.001328,0.0005356,0.000173,4.881e-5,2.006e-5,
    8.319e-6,2.358e-6,6.45e-7,1.278e-7,2.466e-8,9.378e-9,7.45e-10,2.426e-10,2.21e-13,2.64e-14,1.38e-14;
    1.0223,0.28135,0.1092,0.042857,0.014286,0.0051913,0.0015686,0.0010694,0.00053883,0.00036154,
    9.2159e-5,3.4793e-5,3.1132e-5,7.9226e-6,2.2522e-6,6.2943e-7,2.0419e-7,1.2453e-7,4.1941e-8,2.4791e-8,
    1.1547e-8,3.8759e-9,7.444e-10]
    "Decay constant of each term";
  final constant SItf.InverseTime lambdas_c[2]={4.91e-4,3.41e-6} "Decay constants of U-239 and Np-239";
  final constant Real ws_c[2](each unit="MeV")={0.474,0.419} "Energy of a decay of U-239 and Np-239";
  annotation (defaultComponentName="data",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Decay heat of the standard ANSI/ANS-5.1: 23 groups for each of U-235, U-238, Pu-239 and Pu-241, and two for U-239 and Np-239. Give the shares of the fissions in <code>fissions</code>, for example <code>{0.2,0.2,0.5,0.1}</code> for 20 % U-235, 20 % U-238, 50 % Pu-239 and 10 % Pu-241.</p>
<h4>Use</h4>
<ul>
<li><code>captures</code> is the number of neutrons that U-238 captures per fission. The default 0 leaves out the heat of U-239 and Np-239.</li>
<li>For shares that change during a run, take a second record with the shares at the end, and give the kinetics model <code>defs_dh = y*(data_end.efs - kinetics.data_DH.efs)</code>, where <code>kinetics</code> is the name of the model and <code>y</code>, the share of the fission energy that belongs to the end, goes from 0 to 1.</li>
<li>With fission products, give the kinetics model <code>w_f_start = kinetics.data_DH.w_f</code>, the energy of a fission without the decay heat. For shares that change, give <code>dw_f = 1/((1 - y)/w_f_start + y/data_end.w_f) - w_f_start</code> as well, and let the fission sources of the products follow.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>The terms of U-235, U-238 and Pu-239 are those of the edition of 1979, as listed for U-235 and Pu-239 in [LA-7452]. Those of Pu-241 come from a reactor code that uses the standard. Later editions differ by up to 9 % (U-238) from one year after shutdown.</li>
<li>By default the kinetics starts with the decay heat of endless operation, and the slowest groups take up to millions of years to fill. This is too much heat for long times after shutdown. For these, give the kinetics the operation before the start with <code>use_history</code>, or <code>Es_start</code>.</li>
<li>The groups are terms of a fit, not nuclides. Some terms of Pu-241 are negative; the sum is not.</li>
<li>The neutrons that fission products absorb raise the decay heat. This is not included.</li>
<li>Of the heavy nuclides only U-239 and Np-239 are included. Years after shutdown others, such as Pu-238, Am-241 and Cm-244, give much of the heat.</li>
</ul>
<h4>References</h4>
<p>[LA-7452] Yarnell, J. L., and P. J. Bendt. <i>Calorimetric Fission Product Decay Heat Measurements for 239Pu, 233U, and 235U</i>. LA-7452-MS (NUREG/CR-0349), Los Alamos Scientific Laboratory, 1978, Tables XI and XII.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Nuclear/ReactorKinetics/Data/DecayHeat/decayHeat_94_ANS.html\">Point kinetics of a reactor</a> (web page).</p>
</html>"));
end decayHeat_94_ANS;
