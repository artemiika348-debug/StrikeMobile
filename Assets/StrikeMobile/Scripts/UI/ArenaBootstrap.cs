using UnityEngine;
using UnityEngine.UI;
using UnityEngine.EventSystems;
using UnityEngine.AI;

namespace StrikeMobile {
    public class ArenaBootstrap : MonoBehaviour {
        public bool createArenaOnStart=true;
        void Start(){ if(createArenaOnStart) Build(); }
        void Build(){
            if(!FindObjectOfType<EventSystem>()) new GameObject("EventSystem",typeof(EventSystem),typeof(StandaloneInputModule));
            Material wall=Mat(new Color(.28f,.32f,.36f)), floor=Mat(new Color(.18f,.2f,.22f)), cover=Mat(new Color(.42f,.38f,.3f));
            Cube("Arena Floor",new Vector3(0,-.5f,0),new Vector3(50,1,50),floor);
            Cube("North wall",new Vector3(0,2,25),new Vector3(50,4,1),wall);
            Cube("South wall",new Vector3(0,2,-25),new Vector3(50,4,1),wall);
            Cube("East wall",new Vector3(25,2,0),new Vector3(1,4,50),wall);
            Cube("West wall",new Vector3(-25,2,0),new Vector3(1,4,50),wall);
            for(int i=0;i<14;i++) Cube("Cover "+i,new Vector3(Random.Range(-18,18),1,Random.Range(-18,18)),new Vector3(Random.Range(2,5),2,Random.Range(2,5)),cover);
            Cube("Site A marker",new Vector3(-15,.05f,15),new Vector3(5,.1f,5),Mat(new Color(.1f,.5f,.2f)));
            Cube("Site B marker",new Vector3(15,.05f,-15),new Vector3(5,.1f,5),Mat(new Color(.2f,.3f,.7f)));
            GameObject player=new GameObject("Player"); player.transform.position=new Vector3(0,1,-20);
            CharacterController cc=player.AddComponent<CharacterController>(); cc.height=1.8f; cc.radius=.35f;
            GameObject cam=new GameObject("Player Camera"); cam.transform.SetParent(player.transform); cam.transform.localPosition=new Vector3(0,1.55f,0);
            Camera camera=cam.AddComponent<Camera>(); camera.fieldOfView=78; cam.AddComponent<AudioListener>();
            FPSPlayer fps=player.AddComponent<FPSPlayer>(); fps.playerCamera=camera;
            MobileInput mobile=new GameObject("Mobile Input").AddComponent<MobileInput>(); fps.input=mobile;
            GameObject gun=GameObject.CreatePrimitive(PrimitiveType.Cube); gun.name="Prototype weapon"; gun.transform.SetParent(cam.transform); gun.transform.localPosition=new Vector3(.28f,-.25f,.55f); gun.transform.localScale=new Vector3(.16f,.16f,.65f);
            gun.GetComponent<Collider>().enabled=false; Weapon weapon=gun.AddComponent<Weapon>(); weapon.aimCamera=camera;
            GameObject bot=GameObject.CreatePrimitive(PrimitiveType.Capsule); bot.name="Enemy Bot"; bot.transform.position=new Vector3(5,1,5); bot.GetComponent<Renderer>().material=Mat(new Color(.65f,.2f,.15f)); bot.AddComponent<TargetHealth>();
            NavMeshAgent agent=bot.AddComponent<NavMeshAgent>(); SimpleBot ai=bot.AddComponent<SimpleBot>(); ai.player=player.transform;
            Canvas canvas=new GameObject("Mobile HUD",typeof(Canvas),typeof(CanvasScaler),typeof(GraphicRaycaster)).GetComponent<Canvas>(); canvas.renderMode=RenderMode.ScreenSpaceOverlay;
            CanvasScaler scaler=canvas.GetComponent<CanvasScaler>(); scaler.uiScaleMode=CanvasScaler.ScaleMode.ScaleWithScreenSize; scaler.referenceResolution=new Vector2(1920,1080);
            Button fire=MakeButton(canvas.transform,"FIRE",new Vector2(.88f,.28f),mobile); fire.onClick.AddListener(()=>mobile.SetFire(true));
            MakeButton(canvas.transform,"JUMP",new Vector2(.78f,.15f),mobile).onClick.AddListener(mobile.PressJump);
            MakeButton(canvas.transform,"RELOAD",new Vector2(.9f,.12f),mobile).onClick.AddListener(mobile.PressReload);
            MakeButton(canvas.transform,"CROUCH",new Vector2(.68f,.12f),mobile).onClick.AddListener(()=>mobile.SetCrouch(!mobile.Crouch));
            RenderSettings.ambientLight=new Color(.55f,.55f,.6f);
            GameObject light=new GameObject("Sun"); Light l=light.AddComponent<Light>(); l.type=LightType.Directional; l.intensity=1.2f; light.transform.rotation=Quaternion.Euler(50,-30,0);
        }
        Button MakeButton(Transform parent,string label,Vector2 anchor,MobileInput input){
            GameObject go=new GameObject(label,typeof(RectTransform),typeof(Image),typeof(Button)); go.transform.SetParent(parent,false);
            RectTransform rt=go.GetComponent<RectTransform>(); rt.anchorMin=rt.anchorMax=anchor; rt.sizeDelta=new Vector2(150,90);
            go.GetComponent<Image>().color=new Color(.08f,.1f,.13f,.75f);
            GameObject txt=new GameObject("Label",typeof(RectTransform),typeof(Text)); txt.transform.SetParent(go.transform,false);
            Text t=txt.GetComponent<Text>(); t.text=label; t.alignment=TextAnchor.MiddleCenter; t.color=Color.white; t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");
            RectTransform tr=txt.GetComponent<RectTransform>(); tr.anchorMin=Vector2.zero; tr.anchorMax=Vector2.one; tr.offsetMin=tr.offsetMax=Vector2.zero;
            return go.GetComponent<Button>();
        }
        GameObject Cube(string n,Vector3 p,Vector3 s,Material m){GameObject g=GameObject.CreatePrimitive(PrimitiveType.Cube);g.name=n;g.transform.position=p;g.transform.localScale=s;g.GetComponent<Renderer>().material=m;return g;}
        Material Mat(Color c){Material m=new Material(Shader.Find("Standard"));m.color=c;return m;}
    }
}
