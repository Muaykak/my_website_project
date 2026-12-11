import React from 'react'
import './globals.css'
import Link from 'next/link'


interface PageNavigationInfo {
  pageName: string,
  path: string
}

const availablePages: PageNavigationInfo[] = [
  {
    pageName: "Home",
    path: "/"
  },
  {
    pageName: "Projects",
    path: "/projects"
  },
  {
    pageName: "Contact",
    path: "/contact"
  },
  {
    pageName: "About Me",
    path: "/aboutme"

  },

]

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en">
      <body
      className='bg-slate-950 text-white'
      >
        <div className='bg-black/50  flex justify-evenly'>
          { availablePages.map((page) => {
            return (
              <div key={page.pageName}>
                <Link href={page.path}>
                  {page.pageName}
                </Link>
              </div>
            )
          })}

        </div>
        {children}
      </body>
    </html>
  );
}
