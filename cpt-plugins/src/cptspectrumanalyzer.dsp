/* 
    Copyright (C) 2024, Johannes Merten <coldemail@posteo.net>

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

declare name "cptspectrumanalyzer";
declare description "spectrum analyzer";
declare author "Johannes Merten";
declare copyright "Johannes Merten (coldemail@posteo.net)";
declare version "0.10";
declare license "GPL 3.0 or later";

//link the librarys
ba = library("basics.lib");
an = library("analyzers.lib");

// constants used in this program
constant = environment {
	     nchannels = 2; //number of channels; 1 for mono, 2 for stereo
	     ftop = 1100; //frequency top
	     N = 12; //number of bands
	     peakrelease = 1; // peak release in seconds
	   };

//spectrum analyzer
			
bargraphoutput3(x,i) =  _ <:_,_: select2(peakholdcheckbox,_,peakhold(constant.peakrelease))  : ba.linear2db : hbargraph("[%bandorder]band %bandn",-60,0) with{

   //a checkbox for preak hold
  peakholdcheckbox = checkbox("[0] peak hold");

  //peak hold
  peakhold(p)  = an.amp_follower(p);

  //order of bargraphs for bands
  bandorder = constant.N -i+9;

  bandn = bandorder-9;
};

//the analyzer
analyzer = (an.mth_octave_analyzer6e(constant.N/2,constant.ftop,constant.N));

// the process, that is going to be executed; contains the functions that are described before
// constant.nchannels in parallel
process = ninputs<:doubleinputs,
	  (ninputs:>_( analyzer :

		       //bargraph for each band
		       par(i,constant.N,_/ constant.nchannels : bargraphoutput3(_,i))  :>_)) :

	  //necessary for dynamic number of channels
	  ((par(i,constant.nchannels,(_,_)):>_,_),_) : _,attach(_,_) :>ninputs
with {

  //inputs for each channel
  ninputs = par(i,constant.nchannels,_);

  //double the number of channels
  doubleinputs = par(i,constant.nchannels*2,_/2);
  };
