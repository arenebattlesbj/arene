using System.Collections.Generic;
using UnityEngine;
using UnityEngine.InputSystem;

namespace Arene.Arena
{
    public enum Camp { A, B }

    /// <summary>
    /// Cadeau légendaire « Lion royal » : une comète dorée part de la tribune du camp, traverse
    /// l'arène, éclate en crinière au-dessus de l'écran du créateur, fait monter la tribune et affiche
    /// le nom du donateur. Durée fixe, puis la caméra revient : la bataille reprend.
    /// Tout se calcule à partir du temps écoulé (Evaluate) : même rendu sur chaque téléphone,
    /// et captures image par image possibles. Le modèle 3D du lion viendra plus tard (D-002).
    /// </summary>
    public class LegendaryGift : MonoBehaviour
    {
        public const float Duration = 5.5f;
        const float LaunchAt = 0.4f;
        const float ImpactAt = 2.3f;
        const int CometCount = 140;
        const int ManeCount = 260;
        const int RainCount = 320;
        static readonly float[] DensityByTier = { 0.45f, 0.75f, 1f };

        [SerializeField] Camera arenaCamera;
        [SerializeField] Transform screenA;
        [SerializeField] Transform screenB;
        [SerializeField] Renderer crowd;
        [SerializeField] ParticleSystem sparks;
        [SerializeField] MeshRenderer shockwave;
        [SerializeField] TextMesh donorLine;
        [SerializeField] TextMesh giftLine;

        ParticleSystem.Particle[] buffer;
        Vector3[] randomDirs;
        float[] randomA;
        float[] randomB;
        Vector3 stage, right, toCamera, impact, p0, p1, p2;
        Vector3 basePosition;
        Quaternion baseRotation;
        readonly List<int> campMaterials = new();
        readonly List<Color> campColors = new();
        MaterialPropertyBlock block;
        MaterialPropertyBlock empty;
        float sign = 1f;
        float startTime = -1f;
        bool ready;
        bool ghost;        // préchauffage : tout est dessiné, mais invisible
        int prewarmFrames;

        Color CampColor => sign > 0f ? ArenaPalette.CampB : ArenaPalette.CampA;

        void Awake() => Evaluate(-1f);

        // Dessine l'effet invisible pendant deux images au démarrage : les shaders sont compilés
        // avant le premier vrai cadeau, qui ne provoque plus d'à-coup.
        void Start()
        {
            ghost = true;
            prewarmFrames = 2;
            Evaluate(ImpactAt + 0.3f);
        }

        void Update()
        {
            if (prewarmFrames > 0)
            {
                if (--prewarmFrames > 0) return;
                ghost = false;
                Evaluate(-1f);
                return;
            }
            var keyboard = Keyboard.current;
            if (keyboard != null && keyboard.gKey.wasPressedThisFrame) Play("Aïcha", Camp.B, "Lion royal"); // démo
            if (startTime < 0f) return;
            float t = Time.time - startTime;
            Evaluate(t);
            if (t > Duration)
            {
                startTime = -1f;
                Evaluate(-1f);
            }
        }

        /// <summary>Appelé quand le serveur confirme le cadeau (événement GIFT_CONFIRMED).</summary>
        public void Play(string donor, Camp camp, string giftName)
        {
            Configure(donor, camp, giftName);
            startTime = Time.time;
        }

        public void Configure(string donor, Camp camp, string giftName)
        {
            Init();
            sign = camp == Camp.B ? 1f : -1f;
            donorLine.text = donor.ToUpperInvariant();
            giftLine.text = $"offre un {giftName} au camp {(camp == Camp.B ? "bleu" : "orange")}";

            var screen = (camp == Camp.B ? screenB : screenA).GetComponent<Renderer>().bounds;
            impact = new Vector3(screen.center.x, screen.max.y + 1.5f, screen.center.z);
            p0 = stage + right * (sign * 36f) + Vector3.up * 14f - toCamera * 4f;
            p1 = stage + right * (sign * 24f) + Vector3.up * 26f + toCamera * 12f;
            p2 = stage + right * (sign * 10f) + Vector3.up * 20f + toCamera * 5f;

            var materials = crowd.sharedMaterials;
            for (int i = 0; i < materials.Length; i++) crowd.SetPropertyBlock(empty, i);
            campMaterials.Clear();
            campColors.Clear();
            string key = camp == Camp.B ? "crowd_b" : "crowd_a";
            for (int i = 0; i < materials.Length; i++)
            {
                if (materials[i] == null || !materials[i].name.StartsWith(key)) continue;
                campMaterials.Add(i);
                campColors.Add(materials[i].GetColor("_BaseColor"));
            }
        }

        /// <summary>Place tout l'effet à l'instant t (en secondes). Hors de [0, Duration] : rien n'est visible.</summary>
        public void Evaluate(float t)
        {
            Init();
            int n = 0;
            if (t >= 0f && t <= Duration)
            {
                float density = DensityByTier[Mathf.Clamp(QualitySettings.GetQualityLevel(), 0, 2)];
                n = Comet(t, n, density);
                n = Mane(t, n, density);
                n = Rain(t, n, density);
            }
            sparks.SetParticles(buffer, n);
            Shockwave(t);
            CrowdPulse(t);
            Banner(t);
            MoveCamera(t);
        }

        void Init()
        {
            if (ready) return;
            ready = true;
            block = new MaterialPropertyBlock();
            empty = new MaterialPropertyBlock();
            var a = screenA.GetComponent<Renderer>().bounds.center;
            var b = screenB.GetComponent<Renderer>().bounds.center;
            stage = (a + b) / 2f;
            stage.y = 0f;
            right = b - a;
            right.y = 0f;
            right.Normalize();
            basePosition = arenaCamera.transform.position;
            baseRotation = arenaCamera.transform.rotation;
            toCamera = basePosition - stage;
            toCamera.y = 0f;
            toCamera.Normalize();

            var rng = new System.Random(7);
            int total = CometCount + ManeCount + RainCount;
            buffer = new ParticleSystem.Particle[total + 1];
            randomDirs = new Vector3[total];
            randomA = new float[total];
            randomB = new float[total];
            for (int i = 0; i < total; i++)
            {
                randomDirs[i] = new Vector3(Next(rng) * 2f - 1f, Next(rng) * 1.1f - 0.3f, Next(rng) * 2f - 1f).normalized;
                randomA[i] = Next(rng);
                randomB[i] = Next(rng);
            }

            var filter = shockwave.GetComponent<MeshFilter>();
            if (filter.sharedMesh == null) filter.sharedMesh = RingMesh(64, 0.9f);
            sparks.Simulate(0f, true, true);
            sparks.Pause();
            Configure("Aïcha", Camp.B, "Lion royal");
        }

        int Comet(float t, int n, float density)
        {
            const float tail = 0.55f;
            for (int i = 0; i < CometCount; i++)
            {
                if (randomA[i] > density) continue;
                float lag = tail * i / CometCount;
                float local = t - lag;
                if (local < LaunchAt || local > ImpactAt) continue;
                float u = Ease(Mathf.InverseLerp(LaunchAt, ImpactAt, local));
                float k = lag / tail; // 0 : tête, 1 : bout de la traînée
                var color = Color.Lerp(ArenaPalette.Ivory, ArenaPalette.Gold, Mathf.Clamp01(k * 2f));
                color.a = 1f - k;
                Add(ref n, Bezier(u) + randomDirs[i] * (0.6f * k), BezierTangent(u).normalized * 2f, color, Mathf.Lerp(1.1f, 0.25f, k));
            }
            if (t >= LaunchAt && t <= ImpactAt)
            {
                float u = Ease(Mathf.InverseLerp(LaunchAt, ImpactAt, t));
                Add(ref n, Bezier(u), BezierTangent(u).normalized * 0.5f, ArenaPalette.Ivory, 3.2f);
            }
            return n;
        }

        int Mane(float t, int n, float density)
        {
            const float life = 1.6f;
            float age = t - ImpactAt;
            if (age < 0f || age > life) return n;
            for (int i = 0; i < ManeCount; i++)
            {
                int r = CometCount + i;
                if (randomA[r] > density) continue;
                float speed = Mathf.Lerp(12f, 26f, randomB[r]);
                float travel = speed * (1f - Mathf.Exp(-3f * age)) / 3f;
                var color = randomB[r] < 0.25f ? CampColor : ArenaPalette.Gold;
                color.a = 1f - age / life;
                Add(ref n, impact + randomDirs[r] * travel, randomDirs[r] * (speed * Mathf.Exp(-3f * age)), color, 0.6f);
            }
            return n;
        }

        int Rain(float t, int n, float density)
        {
            const float life = 1.8f;
            for (int i = 0; i < RainCount; i++)
            {
                int r = CometCount + ManeCount + i;
                if (randomA[r] > density) continue;
                float age = t - (ImpactAt + 0.1f + randomB[r] * 1.4f);
                if (age < 0f || age > life) continue;
                var spread = new Vector3(randomDirs[r].x, 0f, randomDirs[r].z) * (3f + 9f * randomA[r]);
                var position = impact + spread * (0.4f + 0.3f * age) + Vector3.up * (2.5f * age - 1.75f * age * age);
                var color = ArenaPalette.Gold;
                color.a = 1f - age / life;
                Add(ref n, position, spread * 0.15f + Vector3.up * (2.5f - 3.5f * age), color, 0.35f);
            }
            return n;
        }

        void Add(ref int n, Vector3 position, Vector3 velocity, Color color, float size)
        {
            buffer[n].position = position;
            buffer[n].velocity = velocity;
            buffer[n].startColor = ghost ? Color.clear : color;
            buffer[n].startSize = size;
            buffer[n].startLifetime = 1f;
            buffer[n].remainingLifetime = 1f;
            n++;
        }

        void Shockwave(float t)
        {
            const float life = 1.1f;
            float age = t - ImpactAt;
            shockwave.enabled = age >= 0f && age <= life;
            if (!shockwave.enabled) return;
            float k = age / life;
            float radius = Mathf.Lerp(2f, 24f, Ease(k));
            shockwave.transform.SetPositionAndRotation(new Vector3(stage.x, 0.06f, stage.z), Quaternion.identity);
            shockwave.transform.localScale = new Vector3(radius, 1f, radius);
            var color = ArenaPalette.Gold;
            color.a = ghost ? 0f : 1f - k;
            block.Clear();
            block.SetColor("_BaseColor", color);
            shockwave.SetPropertyBlock(block);
        }

        void CrowdPulse(float t)
        {
            float k = ghost ? 0f : Bump(t, ImpactAt + 0.05f, 0.35f, 1.6f);
            for (int i = 0; i < campMaterials.Count; i++)
            {
                if (k <= 0f)
                {
                    crowd.SetPropertyBlock(empty, campMaterials[i]);
                    continue;
                }
                block.Clear();
                block.SetColor("_BaseColor", campColors[i] * (1f + 0.9f * k));
                crowd.SetPropertyBlock(block, campMaterials[i]);
            }
        }

        void Banner(float t)
        {
            const float appear = ImpactAt + 0.15f, leave = 4.6f, fade = 0.5f; // le nom vient après l'impact
            bool on = t >= appear && t <= leave + fade;
            donorLine.gameObject.SetActive(on);
            giftLine.gameObject.SetActive(on);
            if (!on) return;
            float scale = BackOut(Mathf.Clamp01((t - appear) / 0.3f));
            float alpha = ghost ? 0f : 1f - Mathf.Clamp01((t - leave) / fade);
            var anchor = stage + Vector3.up * 15f + toCamera;
            Place(donorLine, anchor, scale, ArenaPalette.Gold, alpha);
            Place(giftLine, anchor - Vector3.up * 1.8f, scale, ArenaPalette.Ivory, alpha);
        }

        void Place(TextMesh text, Vector3 position, float scale, Color color, float alpha)
        {
            text.transform.SetPositionAndRotation(position, Quaternion.LookRotation(position - arenaCamera.transform.position));
            text.transform.localScale = Vector3.one * scale;
            color.a = alpha;
            text.color = color;
        }

        void MoveCamera(float t)
        {
            float w = ghost || t < 0f || t > Duration
                ? 0f
                : Mathf.SmoothStep(0f, 1f, Mathf.InverseLerp(0.2f, 1.2f, t)) * (1f - Mathf.SmoothStep(0f, 1f, Mathf.InverseLerp(4.3f, Duration, t)));
            float angle = 14f * Mathf.Deg2Rad;
            var direction = (toCamera * Mathf.Cos(angle) + right * (sign * Mathf.Sin(angle))).normalized;
            var giftPosition = stage + direction * 47f + Vector3.up * 21f; // au-dessus des premières rangées
            var giftRotation = Quaternion.LookRotation(stage + Vector3.up * 6f + right * (sign * 2f) - giftPosition);
            arenaCamera.transform.SetPositionAndRotation(
                Vector3.Lerp(basePosition, giftPosition, w),
                Quaternion.Slerp(baseRotation, giftRotation, w));
        }

        Vector3 Bezier(float u)
        {
            float v = 1f - u;
            return v * v * v * p0 + 3f * v * v * u * p1 + 3f * v * u * u * p2 + u * u * u * impact;
        }

        Vector3 BezierTangent(float u)
        {
            float v = 1f - u;
            return 3f * v * v * (p1 - p0) + 6f * v * u * (p2 - p1) + 3f * u * u * (impact - p2);
        }

        static float Ease(float x) => x * x * (3f - 2f * x);

        static float BackOut(float x)
        {
            const float c = 1.70158f;
            x -= 1f;
            return 1f + (c + 1f) * x * x * x + c * x * x;
        }

        static float Bump(float t, float start, float rise, float fall)
        {
            if (t < start) return 0f;
            if (t < start + rise) return Ease((t - start) / rise);
            if (t < start + rise + fall) return 1f - Ease((t - start - rise) / fall);
            return 0f;
        }

        static float Next(System.Random rng) => (float)rng.NextDouble();

        static Mesh RingMesh(int segments, float inner)
        {
            var vertices = new Vector3[segments * 2];
            var triangles = new int[segments * 6];
            for (int i = 0; i < segments; i++)
            {
                float a = i * Mathf.PI * 2f / segments;
                var d = new Vector3(Mathf.Cos(a), 0f, Mathf.Sin(a));
                vertices[i * 2] = d * inner;
                vertices[i * 2 + 1] = d;
                int j = (i + 1) % segments;
                int k = i * 6;
                triangles[k] = i * 2;
                triangles[k + 1] = j * 2;
                triangles[k + 2] = i * 2 + 1;
                triangles[k + 3] = i * 2 + 1;
                triangles[k + 4] = j * 2;
                triangles[k + 5] = j * 2 + 1;
            }
            var mesh = new Mesh { name = "Shockwave", vertices = vertices, triangles = triangles };
            mesh.RecalculateNormals();
            mesh.RecalculateBounds();
            return mesh;
        }
    }
}
