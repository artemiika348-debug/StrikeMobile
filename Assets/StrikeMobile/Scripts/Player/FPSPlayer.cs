using UnityEngine;

namespace StrikeMobile {
    [RequireComponent(typeof(CharacterController))]
    public class FPSPlayer : MonoBehaviour {
        public Camera playerCamera;
        public float walkSpeed = 4.5f, sprintSpeed = 7f, jumpHeight = 1.15f, gravity = -20f;
        public float lookSensitivity = 0.12f, maxLook = 85f;
        public MobileInput input;
        CharacterController cc;
        float verticalVelocity, pitch;
        bool crouching;

        void Awake() { cc = GetComponent<CharacterController>(); }
        void Update() {
            Vector2 move = input ? input.Move : new Vector2(Input.GetAxis("Horizontal"), Input.GetAxis("Vertical"));
            Vector2 look = input ? input.LookDelta : new Vector2(Input.GetAxis("Mouse X"), Input.GetAxis("Mouse Y")) * 8f;
            transform.Rotate(0, look.x * lookSensitivity, 0);
            pitch = Mathf.Clamp(pitch - look.y * lookSensitivity, -maxLook, maxLook);
            if (playerCamera) playerCamera.transform.localRotation = Quaternion.Euler(pitch, 0, 0);

            crouching = input ? input.Crouch : Input.GetKey(KeyCode.LeftControl);
            cc.height = Mathf.Lerp(cc.height, crouching ? 1.15f : 1.8f, Time.deltaTime * 12);
            cc.center = new Vector3(0, cc.height / 2f, 0);
            bool sprint = !crouching && (input ? move.y > .7f : Input.GetKey(KeyCode.LeftShift));
            Vector3 direction = transform.right * move.x + transform.forward * move.y;
            cc.Move(direction * (sprint ? sprintSpeed : walkSpeed) * Time.deltaTime);
            if (cc.isGrounded && verticalVelocity < 0) verticalVelocity = -2f;
            bool jump = input ? input.JumpPressed : Input.GetKeyDown(KeyCode.Space);
            if (jump && cc.isGrounded && !crouching) verticalVelocity = Mathf.Sqrt(jumpHeight * -2f * gravity);
            verticalVelocity += gravity * Time.deltaTime;
            cc.Move(Vector3.up * verticalVelocity * Time.deltaTime);
        }
    }
}
