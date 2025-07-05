/* 
    Copyright (C) 2024, 2025, Johannes Merten <coldemail@posteo.net>

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <https://www.gnu.org/licenses/>.
    */

declare name "cptpulse";
declare description "pulse amp filter";
declare author "Johannes Merten";
declare copyright "Johannes Merten (coldemail@posteo.net)";
declare version "0.14";
declare license "GPL 3.0 or later";

//link the libraries
ba = library("basics.lib");
ma = library("maths.lib");
si = library("signals.lib");
fi = library("effect.lib");
os = library("oscillators.lib");
cptbasics = library("lib/basics.lib");

// constants used in this program
constant = environment {
	     nchannels = 2;// number of channels; 1 for mono, 2 for stereo
	     peak_bandwidth = 200;// the bandwidth for applying the peak
	   };

// the pulse
//a slider for the frequency of the pulse effect
pulsefreq = hslider("[1][lv2:integer]frequency", 0, 0, 20000, 1) : si.smoo;

pulse = _<:(square)*_
with {

  //a low frequency square wave
  square = os.lf_squarewavepos(pulsefreq);
};

//higphass filter
highpass = fi.highpass(1,1+(pulsefreq*(highpassfactor/100))) with {

  //a slider for the highpass factor
  highpassfactor = hslider("[3][lv2:integer]highpass factor", 0, 0, 100, 1) : si.smoo;
};

//lowpass filter
lowpass = fi.lowpass(1, 1+20000-(pulsefreq*(lowpassfactor/100))) with {

  //a slider for the lowpass factor
  lowpassfactor = hslider("[4][lv2:integer]lowpass factor", 0, 0, 100, 1) : si.smoo;
};

//peak filter
peak =  fi.peak_eq(peaklevel/3, 1+pulsefreq, constant.peak_bandwidth) with {

  //a slider for the peak factor
  peaklevel = hslider("[5][lv2:integer]peak factor", 0, 0, 100, 1) : si.smoo;
};

// the process, that is going to be executed; contains the functions that are described before
// constant.nchannels in parallel
process = par(i, constant.nchannels, cptbasics.bargraphinput(i) :
				     
				     cptbasics.stereodrywetmonofx (i, pulse : lowpass : highpass : peak) :
				     
				     cptbasics.bargraphoutput(i));
