// Last Shift 1.0. Offline stereo score. node score.mjs --render [track ...]
// Set FFMPEG to an encoder with libvorbis. Input consists entirely of synthesized voices.
import {spawnSync} from "node:child_process"
import {fileURLToPath} from "node:url"
const SR=44100, pi=Math.PI, tau=2*pi
const {sin,exp,min,max,tanh,round}=Math
const pitch=n=>440*2**((n-69)/12)
const songs={
 // tempo, tonic, kick, backbeat, bass, progression, motif, foreground instrument
 5:[111,34,[0,3,6,9,10,14],[8],[0,2,6,10,13],[0,-1,0,5,-2,3,1,-1],[12,7,13,12,6,3,7,6],"anvil"],
 10:[168,36,[0,7,10,13],[4,12],[0,3,6,9,11,14,15],[0,3,7,5,0,3,-2,1],[7,10,12,15,12,13,10,6],"engine"],
 15:[120,35,[0,6,10,14],[8,15],[0,6,8,11],[0,5,3,-2,0,7,6,1],[19,24,25,19,15,17,24,22],"choir"],
 20:[134,38,[0,4,8,12],[4,12],[0,3,6,7,10,14],[0,0,-4,-1,0,-2,-4,-5],[12,19,22,18,12,15,10,7],"arc"],
 25:[103,33,[0,2,7,8,11,13],[4,12],[0,2,4,7,11,13],[0,0,6,5,0,0,-2,-1],[6,7,13,12,6,5,3,0],"magnet"],
 30:[142,39,[0,4,8,12],[4,12],[2,5,6,9,10,14],[0,-2,-4,-2,0,3,1,-2],[12,19,24,26,19,22,15,14],"glass"],
 35:[148,36,[0,3,8,11],[4,12],[0,3,6,8,11,14],[0,0,3,3,5,5,-2,-1],[12,7,15,12,12,7,15,12],"twin"],
 40:[156,35,[0,4,7,10],[8],[0,3,7,10,14],[0,1,-2,-4,0,6,3,1],[12,13,19,18,15,12,7,6],"command"]
}
const phases={core_overload:[20,1],twin_split:[35,1],dispatch_lock:[40,1],dispatch_critical:[40,2]}
const score=Object.fromEntries(Object.keys(songs).map(w=>["boss"+w,[+w,0]]))
Object.assign(score,phases)
function render(key,[wave,phase]){
 const [bpm,base,kicks,snares,bass,changes,melody,voice]=songs[wave]
 const bars=wave===10?48:40, beat=60/bpm, unit=beat*SR/4
 const n=round(bars*16*unit)
 const left=new Float32Array(n), right=new Float32Array(n), duck=new Float32Array(n).fill(1)
 let seed=wave+11117
 const mix=(kind,start,duration,note,level,pan=0)=>{
   const at=round(unit*start), count=round(duration*SR), f=tau*pitch(note)
   const l=level*Math.sqrt(1-pan), r=level*Math.sqrt(1+pan)
   let prev=0, low=0, mid=0
   for(let j=0;j<count;j++){
     const i=(j+at)%n, t=j/SR, u=j/count, p=f*t
     seed=(Math.imul(seed,1664525)+1013904223)>>>0
     const noise=seed/2147483648-1, high=noise-prev
     prev=noise
     low+=.032*(noise-low)
     mid+=.27*(noise-mid)
     let x=0
     switch(kind){
       case "kick":{
         const z=p+tau*4.3*(1-exp(-38*t))
         x=tanh(1.75*sin(z)+.34*sin(2*z))*exp(-10*t)+.25*noise*exp(-190*t)
         break
       }
       case "snare":
         x=.89*sin(p+3*(1-exp(-86*t)))*exp(-25*t)+(.62*noise+mid+low)*exp(-15*t)
         break
       case "rim":
         x=(sin(p)+.41*sin(3.21*p)+.31*sin(5.58*p)+.19*high)*exp(-13*t)
         break
       case "hat":
         x=(.51*high+.18*noise+.15*sin(2.84*p))*exp(-5*u)
         break
       case "wash":
         x=(mid-low)*sin(pi*u)**2
         break
       case "bass":{
         const z=p+.26*exp(-48*t)
         const rasp=sin(z*1.998+.8*sin(3*z))+sin(2.01*z+2.6*sin(8*t))*.53
         x=(.77*sin(z)+.37*tanh((1.85+phase*.6)*rasp))*(1-exp(-144*t))*(1-.32*u)
         break
       }
       case "cloud":
         x=(sin(p+.3*sin(3*t))+.48*sin(p*1.007)+.29*sin(2.001*p))*sin(pi*u)**2
         break
       case "anvil":
         x=(sin(p)+.54*sin(p*1.51)+.38*sin(p*3.93)+.19*sin(p*6.35))*exp(-5*t)
         break
       case "engine":
         x=tanh(1.8*(sin(p+.52*sin(2*p))+sin(p*1.015)+.25*sin(p*4)))*exp(-2.6*u)
         break
       case "choir":
         x=(sin(p+.8*sin(p*1.003))+.52*sin(.997*p+.19*sin(27*t))+.4*sin(2.002*p))*sin(pi*u)**1.5
         break
       case "arc":
         x=tanh(1.8*(sin(p+2.5*sin(2*p)*exp(-10*t))+.35*sin(p*2.99)))*exp(-3.9*u)
         break
       case "magnet":
         x=(sin(p+2.1*sin(19*t))+.25*sin(p*2.44)+.36*sin(1.01*p))*exp(-2.9*u)
         break
       case "glass":
         x=sin(p+1.6*sin(3.008*p)*exp(-4*t))*(.71+.28*sin(2*tau*t/beat))*exp(-3*u)
         break
       case "twin":
         x=(sin(p+1.64*sin(p*(pan>0?1.99:3.01))*exp(-9*t))+.38*sin(p*1.501))*exp(-3.1*u)
         break
       case "command":
         x=tanh((1.2+.65*phase)*(sin(p)+.66*sin(1.5*p)+.29*sin(p*3.02)+.13*sin(5.01*p)))*exp(-1.6*u)
         break
     }
     x*=min(1,j/(kind==="kick"?10:64),(count-1-j)/405)
     if(kind==="bass"||kind==="cloud"||kind===voice) x*=duck[i]
     left[i]+=l*x; right[i]+=r*x
   }
 }
 // Pump the bass and chord beds with the kick. Drops open space before each new eight-bar phrase.
 for(let bar=0;bar<bars;bar++){
   const k=bar%8, a=bar*16, section=bar>>3
   const root=base+changes[(bar>>1)%8]
   const breakbar=section===2&&k<4, fill=k===7, heavy=phase>0||section===1||section>=3
   let grid=breakbar?[0,10]:kicks.slice()
   if(heavy&&k%2)grid.push(15)
   if(phase===1&&wave===35)grid=[0,3,6,8,10,13]
   if(phase===1&&wave===40)grid=[0,3,4,8,11,12]
   if(phase===2)grid=[0,2,4,7,8,10,12,14]
   for(const pos of grid){
     mix("kick",a+pos,.43,base,.80)
     for(let j=0;j<unit*2;j++){
       const i=(round((a+pos)*unit)+j)%n
       duck[i]=min(duck[i],1-.68*exp(-24*j/SR))
     }
   }
   for(const pos of (phase&&wave===40?[4,12]:snares)){
     mix("snare",a+pos+.027,.32,51+(wave%4),.48)
     mix("rim",a+pos+.08,.45,root+24,.105,.35)
   }
   for(let j=0;j<16;j+=(breakbar?4:heavy?1:2)){
     mix("hat",a+j+(j%2?.09:0),j%8===6?.21:.082,85,.089*(j%4===2?1:.47),j%2?-.37:.24)
   }
   if(k%2===0) [12,19,27,34].forEach((v,i)=>mix("cloud",a+i*.16,beat*9.4,root+v,.065,[-.6,.55,-.34,.32][i]))
   const riff=breakbar?[0,8]:(phase===2?[0,2,3,6,7,8,10,11,14,15]:bass)
   riff.forEach((v,j)=>{
     let offset=fill&&j===riff.length-1?7:(heavy&&j%3===2?12:0)
     mix("bass",a+v,min(.91,beat*(.236*((riff[j+1]??16)-v))),root+offset,.39)
   })
   const pattern=breakbar?[0,9]:wave===35?(phase?[0,3,5,7,8,11,14,15]:[0,3,6,8,11,14]):wave===15?[0,6,12]:wave===30?[2,5,8,11,14]:wave===25?[0,4,7,11]:heavy?[0,3,6,7,10,13,15]:[0,6,10,14]
   pattern.forEach((v,j)=>{
     const position=(j+2*(bar%4)+section)%8
     const pitch=root+melody[position]+(phase===2&&j%2?12:0)
     const side=wave===35?(v<8?-.5:.5):(j%2?-.29:.29)
     mix(voice,a+v,beat*(wave===15?3.5:wave===25?1.8:1.13),pitch,.16,side)
     if((section>=1||phase)&&j%2===0)mix(voice,a+v+3,beat*.96,pitch+12,.054,-side)
     if(wave===35&&phase)mix("arc",a+v+1,beat*.63,pitch+7,.12,-side)
   })
   if([5,25,40].includes(wave))for(const j of [1,6,11,13])mix("rim",a+j,.36,root+31+(j%2)*7,.107,j%2?.49:-.49)
   if(fill){
     mix("wash",a+7,beat*3.4,base,.19,-.13)
     for(let k=0;k<6;k++)mix("snare",a+12+k*.65,.16,50+k,.081+k*.04,k/10-.25)
   }
 }
 // Early stereo reflections wrap across the loop boundary.
 for(const ch of [left,right]){
   const src=ch.slice(), d=ch===left?1949:2699
   for(let i=0;i<n;i++)ch[i]+=.089*src[(n+i-d)%n]+.041*src[(n+i-3*d)%n]
 }
 let rms=0
 for(const ch of [left,right]) for(let i=0;i<n;i++)rms+=ch[i]**2
 const gain=(.117+phase*.004)/Math.sqrt(rms/(2*n))
 const data=Buffer.alloc(n*4)
 let peak=0,power=0
 for(const [c,ch] of [left,right].entries()){
   for(let i=0;i<n;i++){
     const v=.82*tanh(ch[i]*gain/.82)
     peak=max(peak,Math.abs(v));power+=v*v
     data.writeInt16LE(round(v*32767),i*4+c*2)
   }
 }
 console.log(key,bpm,"BPM",n/SR,"sec, peak",peak,"rms",Math.sqrt(power/(2*n)))
 const file=fileURLToPath(new URL(key+".ogg",import.meta.url))
 const r=spawnSync(process.env.FFMPEG||"ffmpeg",["-loglevel","error","-y","-f","s16le","-ar",SR,"-ac",2,"-i","pipe:0","-c:a","libvorbis","-q:a","4",file],{input:data,windowsHide:true})
 if(r.error||r.status!==0) throw r.error||Error(r.stderr.toString())
}
if(process.argv.includes("--render")){
 const selection=process.argv.slice(3)
 for(const [key,def] of Object.entries(score)) if(!selection.length||selection.includes(key))render(key,def)
}
