within TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts;
record fissionProducts_cut6_U235_Pu239
  "H-3, I-135, Xe-135 and lumped groups of U-235 and Pu-239"
  extends PartialFissionProduct(
    extraPropertiesNames={"1-H-3","53-I-135","54-Xe-135","54-Xe-135m","Gas","Noble Metal",
        "Other","Gas-R-XXL","Noble Metal-R-XXL","Other-R-XXL","Gas-R-XL","Noble Metal-R-XL",
        "Other-R-XL","Gas-R-L","Noble Metal-R-L","Other-R-L","Gas-R-M","Noble Metal-R-M","Other-R-M",
        "Gas-R-S","Noble Metal-R-S","Other-R-S","Gas-R-XS","Noble Metal-R-XS","Other-R-XS"},
    fissionSourceNames={"U235","Pu239"},
    fissionTypes={"thermal","fast"},
    C_nominal=fill(1e14, nC),
    fissionYields={if k == 1 then fissionYield_t[i, j] else fissionYield_f[i, j]
        for k in 1:2,j in 1:nFS,i in 1:nC},
    // Lines of the lumped groups: gases, noble metals, others; from XXL to XS. How they were made is on the page of the record
    lambdas={1.782833500456991e-09, 2.926153244511758e-05, 2.1065742176025565e-05, 0.0007555561157182748,
        0, 0, 0,
        1.24e-08, 1.24e-08, 3.18e-07,
        1.22e-06, 1.3e-06, 3.72e-06,
        1.51e-05, 1.27e-05, 4.93e-05,
        0.000127, 0.000188, 0.000415,
        0.00309, 0.00188, 0.0127,
        0.0558, 0.0553, 0.294},
    w_near_decay=1.6022e-16*{5.682, 339, 320, 98,
        0, 0, 0,
        3554, 4856, 4757,
        4226, 3074, 2654,
        1885, 2395, 5107,
        1842, 2074, 3414,
        3380, 3229, 3488,
        3061, 4462, 4848},
    w_far_decay=1.6022e-16*{0, 1578, 248, 429,
        0, 0, 0,
        1946, 2144, 3243,
        1274, 3926, 5346,
        3615, 4605, 2893,
        3658, 4926, 4586,
        2120, 3771, 4512,
        2439, 2538, 3152},
    sigmasA=sigmasA_t,
    parents={
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0.835,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0.165,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {1,0,0,0,0,0,0,1,0,0,1,0,0,1,0,0,1,0,0,1,0,0,1,0,0},
        {0,0,0,0,0,0,0,0,1,0,0,1,0,0,1,0,0,1,0,0,1,0,0,1,0},
        {0,0,1,0,0,0,0,0,0,1,0,0,1,0,0,1,0,0,1,0,0,1,0,0,1},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
        {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}});
  parameter SI.Area[nC] sigmasA_t = 1e-28*{0.0,0.0,2650000.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,
        0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0} "Thermal absorption cross-section";
  parameter SI.Area[nC] sigmasA_f = 1e-28*{0.0,0.0,0.049,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,
        0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0} "Absorption cross-section in a fast reactor, mean over a Maxwell spectrum of 30 keV";
  // Yields of Xe-135 and Xe-135m: the cumulative yield less what comes from the decay of the parents, of which parents takes account:
  // Xe-135m = cumulative - 0.165*I-135, Xe-135 = cumulative - I-135 - Xe-135m
 parameter Real[nC,nFS] fissionYield_t=0.01*transpose({
 {0.0108, 6.39, 6.61 - 6.39 - (1.22 - 0.165*6.39), 1.22 - 0.165*6.39,
  0.9049, 4.141, 12.4044,
  0.01581, 2.632, 5.331, 0.2432, 0.7646, 3.444,
  0.1911, 3.146, 9.658, 3.279, 3.961, 20.96,
  9.304, 13.47, 34.55, 10.79, 22.0, 32.2},
 {0.0142, 6.33, 7.36 - 6.33 - (1.78 - 0.165*6.33), 1.78 - 0.165*6.33,
  15.56, 19.01, 13.7419,
  0.0, 2.972, 4.737, 0.2568, 1.124, 3.795,
  0.06225, 3.305, 6.656, 1.261, 6.009, 18.73,
  5.657, 20.38, 21.56, 2.603, 24.06, 21.16}}) "Fission yield per thermal fission";
 parameter Real[nC,nFS] fissionYield_f=0.01*transpose({
 {0.0108, 6.01, 6.32 - 6.01 - (1.23 - 0.165*6.01), 1.23 - 0.165*6.01,
  4.795, 4.406, 8.0826,
  0.01862, 2.576, 5.287, 0.2325, 0.7449, 3.62,
  0.2244, 3.107, 9.892, 2.69, 3.578, 21.18,
  7.87, 14.48, 33.97, 9.346, 23.09, 34.49},
 {0.0142, 6.24, 7.5 - 6.24 - (1.97 - 0.165*6.24), 1.97 - 0.165*6.24,
  14.9, 18.54, 14.7909,
  0.0, 2.68, 4.731, 0.2481, 1.13, 3.783,
  0.05105, 2.956, 5.927, 1.245, 6.482, 18.91,
  5.011, 20.78, 21.02, 3.515, 25.04, 20.76}}) "Fission yield per fast fission";
  annotation (defaultComponentName="data",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>A short list of the fission products of U-235 and Pu-239: tritium, I-135, Xe-135 and Xe-135m by themselves, and all others lumped into gases (Kr, Xe), noble metals (Zn to Se, Nb to Te) and the rest. The groups with <code>-R-</code> decay, from <code>XS</code>, the shortest-lived, to <code>XXL</code>; those without are stable. Set the fissile sources and the fission types as for <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.fissionProducts_91_U235_Pu239\">fissionProducts_91_U235_Pu239</a>.</p>
<p>I-135 decays to Xe-135, 16.5 % of it by way of Xe-135m [ENDF]. The yields of Xe-135m and Xe-135 are the direct ones: the cumulative yields, which are in the code, less what comes from these decays.</p>
<h4>Decay heat</h4>
<p>The yields and decay constants of the lumped groups are fitted, so that together with the single nuclides they give the decay heat of the standard ANSI/ANS-5.1-1979 for thermal fission, with the parameters listed in [LA-7452]. How this heat divides among the three kinds of elements and into near (electrons) and far (gamma rays), and how fast fission differs from thermal fission, follows from the yields and decay data of [ENDF]. The deviation from the standard, in %, at the time <code>t</code> after the end of the fissions:</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"3\">
<tr><th>t [s]</th><th>U-235, pulse</th><th>U-235, long operation</th><th>Pu-239, pulse</th><th>Pu-239, long operation</th></tr>
<tr><td>0</td><td></td><td>0.0</td><td></td><td>-0.3</td></tr>
<tr><td>1</td><td>0.4</td><td>0.5</td><td>-6.8</td><td>0.6</td></tr>
<tr><td>10</td><td>-5.4</td><td>-0.3</td><td>-2.0</td><td>0.2</td></tr>
<tr><td>100</td><td>6.1</td><td>-1.4</td><td>-5.6</td><td>0.9</td></tr>
<tr><td>1e3</td><td>-5.1</td><td>-1.6</td><td>2.2</td><td>-0.1</td></tr>
<tr><td>1e4</td><td>-6.0</td><td>-2.4</td><td>-1.1</td><td>0.6</td></tr>
<tr><td>1e5</td><td>-6.9</td><td>-4.1</td><td>-2.7</td><td>0.6</td></tr>
<tr><td>1e6</td><td>-6.9</td><td>-6.9</td><td>-6.8</td><td>-0.3</td></tr>
</table>
<p>In long operation the products give off 13.2 MeV per thermal fission of U-235 and 10.9 MeV for Pu-239. A little less than half of it is <code>w_far_decay</code>.</p>
<h4>Atoms</h4>
<p>A fission makes two atoms and the tritium, and every decay turns one atom into one other. An atom of a lumped group becomes a stable one of the same kind in a single decay. It releases 5.5 MeV (gases), 7 MeV (noble metals) or 8 MeV (others), as much as the several decays in a row of a real product.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The decay heat is within 9 % of the standard from 1 s to 1e5 s after the end of the fissions and within about 15 % up to 1e6 s, for any time of operation. The largest deviations, on the high side, follow one to four months or three to twenty years of operation. Do not use the record for later times: at 1e7 s it is up to 41 % too low or 21 % too high, depending on the time of operation, and at 1e8 s it can be three times too high.</li>
<li>The heat of each kind of element is less sure than the sum: within 13 % of [ENDF] in long operation, but at single times after it or after a pulse it can be 40 % off and more, for the gases up to a factor of 3.</li>
<li>The lumped groups do not absorb neutrons, and the heat of the actinides, such as U-239 and Np-239, is not included.</li>
</ul>
<h4>References</h4>
<p>[LA-7452] Yarnell, J. L., and P. J. Bendt. <i>Calorimetric Fission Product Decay Heat Measurements for 239Pu, 233U, and 235U</i>. LA-7452-MS (NUREG/CR-0349), Los Alamos Scientific Laboratory, 1978, Tables XI and XII.</p>
<p>[ENDF] Brown, D. A., et al. <i>ENDF/B-VIII.0: The 8th Major Release of the Nuclear Reaction Data Library</i>. Nuclear Data Sheets 148, 1, 2018.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Nuclear/ReactorKinetics/Data/FissionProducts/fissionProducts_cut6_U235_Pu239.html\">Fission products and xenon</a> (web page).</p>
</html>"));
end fissionProducts_cut6_U235_Pu239;
