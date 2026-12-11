import Image from "next/image";
import ProfileImage from "./assets/main-profile-image.jpg"


export default function Page() {

    return (
    <div className="flex flex-col">

        <div className="mx-auto text-4xl m-5 mt-30">
            ABOUT ME
        </div>

        <div className="bg-white/40 m-5 p-4 flow-root mx-auto w-[clamp(1rem,80vw,60rem)]">
            <div className="mt-10 m-5 w-[clamp(1rem,60vw,25rem)] float-left">
                <Image src={ProfileImage} alt="Profile Image" placeholder="blur" />
            </div>

            <div className="min-w-20">
                Lorem ipsum dolor sit amet consectetur adipisicing elit. Illo nihil totam, dolorem error a dolore libero rerum eaque. Odio eaque velit voluptatibus quos molestiae obcaecati a expedita qui molestias quasi.
                Lorem ipsum dolor sit amet consectetur, adipisicing elit. Iusto quaerat soluta maxime suscipit cum molestiae praesentium cumque repellendus, laboriosam ab eligendi itaque, distinctio perferendis hic. Nisi vitae debitis maxime atque!
                Lorem ipsum dolor sit amet consectetur, adipisicing elit. Iusto quaerat soluta maxime suscipit cum molestiae praesentium cumque repellendus, laboriosam ab eligendi itaque, distinctio perferendis hic. Nisi vitae debitis maxime atque!
                Lorem ipsum dolor sit amet consectetur, adipisicing elit. Iusto quaerat soluta maxime suscipit cum molestiae praesentium cumque repellendus, laboriosam ab eligendi itaque, distinctio perferendis hic. Nisi vitae debitis maxime atque!
                Lorem ipsum dolor sit amet consectetur, adipisicing elit. Iusto quaerat soluta maxime suscipit cum molestiae praesentium cumque repellendus, laboriosam ab eligendi itaque, distinctio perferendis hic. Nisi vitae debitis maxime atque!
            </div>
        </div>
        
        <div>
            
        </div>


    </div>
    )
}