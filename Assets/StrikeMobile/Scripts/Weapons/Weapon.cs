using System.Collections;
using UnityEngine;

namespace StrikeMobile {
    public class Weapon : MonoBehaviour {
        public Camera aimCamera;
        public int damage=28, magazineSize=30, reserveAmmo=90;
        public float fireRate=0.095f, range=120f, reloadTime=1.8f, recoil=1.1f;
        public ParticleSystem muzzleFlash;
        public AudioSource shotAudio;
        public int Ammo {get; private set;}
        float nextShot; bool reloading;
        FPSPlayer owner;
        void Start(){ Ammo=magazineSize; owner=GetComponentInParent<FPSPlayer>(); }
        void Update(){
            bool fire=MobileInputRef() ? MobileInputRef().FireHeld : Input.GetMouseButton(0);
            bool reload=MobileInputRef() ? MobileInputRef().ReloadPressed : Input.GetKeyDown(KeyCode.R);
            if(reload && !reloading) StartCoroutine(Reload());
            if(fire && Time.time>=nextShot && !reloading) Shoot();
        }
        MobileInput MobileInputRef()=>owner ? owner.input : null;
        void Shoot(){
            if(Ammo<=0){ nextShot=Time.time+fireRate; return; }
            Ammo--; nextShot=Time.time+fireRate;
            if(muzzleFlash) muzzleFlash.Play(); if(shotAudio) shotAudio.Play();
            if(aimCamera && Physics.Raycast(aimCamera.transform.position,aimCamera.transform.forward,out RaycastHit hit,range)){
                TargetHealth target=hit.collider.GetComponentInParent<TargetHealth>();
                if(target) target.TakeDamage(damage);
            }
            if(aimCamera) aimCamera.transform.localRotation*=Quaternion.Euler(-recoil,Random.Range(-recoil*.35f,recoil*.35f),0);
        }
        IEnumerator Reload(){
            if(Ammo>=magazineSize || reserveAmmo<=0) yield break;
            reloading=true; yield return new WaitForSeconds(reloadTime);
            int needed=magazineSize-Ammo, loaded=Mathf.Min(needed,reserveAmmo);
            Ammo+=loaded; reserveAmmo-=loaded; reloading=false;
        }
    }
    public class TargetHealth : MonoBehaviour {
        public int health=100;
        public void TakeDamage(int amount){ health-=amount; if(health<=0) Destroy(gameObject); }
    }
}
